import 'dart:async';
import 'package:bonsoir/bonsoir.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'multiplayer_state.dart';
import 'package:hidden_word/features/game/presentation/cubit/game_cubit.dart';
import 'package:hidden_word/features/game/presentation/cubit/game_state.dart';
import 'package:hidden_word/features/multiplayer/data/models/network_message.dart';
import 'package:hidden_word/features/multiplayer/domain/services/multiplayer_service.dart';
import 'package:hidden_word/features/qr/services/qr_service.dart';
import 'package:hidden_word/features/settings/presentation/cubit/settings_cubit.dart';

class MultiplayerCubit extends Cubit<MultiplayerState> {
  final GameCubit gameCubit;
  final MultiplayerService multiplayerService;
  final SettingsCubit settingsCubit;
  
  StreamSubscription<GameState>? _gameSubscription;
  final Map<WebSocketChannel, String> _connectedClients = {};
  final Set<String> _mockPlayers = {};
  final Set<String> _readyPlayers = {};
  final Map<String, String> _playerVotes = {};
  bool _votingRoundResolved = false;
  GamePhase? _lastHostPhase;

  MultiplayerCubit({
    required this.gameCubit,
    required this.multiplayerService,
    required this.settingsCubit,
  }) : super(MultiplayerState(
          playerName: settingsCubit.state.playerName.isNotEmpty
              ? settingsCubit.state.playerName
              : _generateRandomAgentName(),
        ));

  static String _generateRandomAgentName() {
    final names = ['SHADOW', 'ECHO', 'SILENT', 'SPECTER', 'GHOST', 'VIPER', 'NOVA', 'RAVEN', 'CIPHER', 'ORACLE', 'COBRA', 'PHANTOM', 'NEON', 'TITAN', 'ZENITH'];
    final suffixes = ['AGENT', 'OPERATOR', 'WALKER', 'BLADE', 'SOUL', 'MIND', 'ZERO', 'HUNTER', 'STRIKER', 'VANGUARD'];
    final rand = DateTime.now().millisecond;
    final name = names[rand % names.length];
    final suffix = suffixes[(rand ~/ names.length) % suffixes.length];
    final id = (rand % 900) + 100;
    return '$name $suffix $id';
  }

  void setPlayerName(String name) {
    if (name.trim().isEmpty) return;
    emit(state.copyWith(playerName: name.trim()));
  }

  void prepareNewSession() {
    _readyPlayers.clear();
    _playerVotes.clear();
    _votingRoundResolved = false;
    _lastHostPhase = null;
  }

  // --- HOSTING ---
  Future<void> startHosting(String roomName) async {
    try {
      if (state.status == MultiplayerStatus.hosting) {
        await stopMultiplayer();
      }

      emit(state.copyWith(status: MultiplayerStatus.hosting, clearError: true));

      final result = await multiplayerService.startServer(
        roomName: roomName,
        onClientMessage: _handleClientMessage,
        onClientDisconnected: (client) {
          final name = _connectedClients[client];
          _connectedClients.remove(client);
          if (name != null) {
            _readyPlayers.remove(name);
            _playerVotes.remove(name);
            gameCubit.setPlayersReadyCount(_readyPlayers.length);
            _broadcastRosterUpdate();
            _reevaluateAfterRosterChange();
          }
        },
      );

      _gameSubscription = gameCubit.stream.listen(_onGameStateForHostAndClients);

      emit(state.copyWith(
        status: MultiplayerStatus.hosting,
        hostIp: result['ip'],
        hostPort: result['port'],
        roomName: roomName,
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(status: MultiplayerStatus.error, errorMessage: e.toString()));
    }
  }

  void _onGameStateForHostAndClients(GameState gameState) {
    if (state.status == MultiplayerStatus.hosting &&
        gameState.phase != _lastHostPhase) {
      _lastHostPhase = gameState.phase;
      // Each fresh voting round starts with a clean ballot; a new game
      // (reveal) also clears ready flags from the previous game.
      if (gameState.phase == GamePhase.voting) {
        _playerVotes.clear();
        _votingRoundResolved = false;
      } else if (gameState.phase == GamePhase.reveal) {
        _readyPlayers.clear();
        _playerVotes.clear();
        _votingRoundResolved = false;
      }
    }

    _broadcastPhaseSync(gameState);

    if (state.status != MultiplayerStatus.hosting) return;
    if (gameState.phase == GamePhase.voting &&
        gameState.timerSeconds == 0 &&
        !_votingRoundResolved) {
      _tallyVotesAndFinish();
    }
  }

  // --- DISCOVERY ---
  Future<void> searchHosts() async {
    try {
      emit(state.copyWith(
        status: MultiplayerStatus.searching,
        discoveredServices: const [],
        clearError: true,
      ));

      await multiplayerService.startDiscovery(
        onServicesUpdate: (services) {
          emit(state.copyWith(discoveredServices: services));
        },
      );
    } catch (e) {
      emit(state.copyWith(status: MultiplayerStatus.error, errorMessage: e.toString()));
    }
  }

  // --- QR CONNECTION ---
  /// Connects directly to a host using data parsed from a QR code.
  /// Mirrors [connectToHost] but uses raw IP/port instead of a BonsoirService.
  Future<void> connectByQr(QrData data) async {
    try {
      gameCubit.resetSession();
      emit(state.copyWith(status: MultiplayerStatus.connecting, clearError: true));

      final result = await multiplayerService.connectDirectly(
        ip: data.ip,
        port: data.port,
        onMessage: _handleHostMessage,
        onDone: () => stopMultiplayer(),
      );

      multiplayerService.sendToHost(NetworkMessage(
        type: NetworkMessageType.action,
        payload: {'action': 'JOIN', 'playerName': state.playerName},
      ).encode());

      emit(state.copyWith(
        status: MultiplayerStatus.connected,
        hostIp: result['ip'],
        hostPort: result['port'],
        roomName: data.roomName,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MultiplayerStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // --- CLIENT CONNECTION ---
  Future<void> connectToHost(BonsoirService service) async {
    try {
      gameCubit.resetSession();
      emit(state.copyWith(status: MultiplayerStatus.connecting, clearError: true));

      final result = await multiplayerService.connectToHost(
        service: service,
        onMessage: _handleHostMessage,
        onDone: () => stopMultiplayer(),
      );

      multiplayerService.sendToHost(NetworkMessage(
        type: NetworkMessageType.action,
        payload: {'action': 'JOIN', 'playerName': state.playerName},
      ).encode());

      emit(state.copyWith(
        status: MultiplayerStatus.connected,
        hostIp: result['ip'],
        hostPort: result['port'],
        roomName: service.attributes['roomName'] ?? service.name,
      ));
    } catch (e) {
      emit(state.copyWith(status: MultiplayerStatus.error, errorMessage: e.toString()));
    }
  }

  // --- MESSAGE HANDLING ---
  void _handleClientMessage(WebSocketChannel client, dynamic message) {
    if (message is String) {
      final networkMessage = NetworkMessage.decode(message);
      if (networkMessage.type == NetworkMessageType.action) {
        final action = networkMessage.payload['action'];

        if (action == 'JOIN') {
          final playerName =
              networkMessage.payload['playerName'] as String? ?? 'Unknown';
          _connectedClients[client] = playerName;
          _broadcastRosterUpdate();
          return;
        }

        // For all other actions the voter/ready identity is the name this
        // connection registered with at JOIN time — never a client-supplied
        // payload value, so a client cannot act on another player's behalf.
        final senderName = _connectedClients[client];
        if (senderName == null) return;

        if (action == 'READY') {
          _addReadyPlayer(senderName);
        } else if (action == 'VOTE') {
          final votedPlayerName = networkMessage.payload['votedPlayerName'] as String?;
          if (votedPlayerName != null) {
            _playerVotes[senderName] = votedPlayerName;
            if (_allVotesIn()) {
              _tallyVotesAndFinish();
            }
          }
        }
      }
    }
  }

  /// After a player leaves mid-round, the remaining players may now satisfy the
  /// completion condition for the current phase, so re-check it here.
  void _reevaluateAfterRosterChange() {
    if (state.status != MultiplayerStatus.hosting) return;
    final phase = gameCubit.state.phase;
    if (phase == GamePhase.reveal && _allPlayersReady()) {
      gameCubit.startDiscussion(isHost: true);
    } else if (phase == GamePhase.voting && _allVotesIn()) {
      _tallyVotesAndFinish();
    }
  }

  void _addReadyPlayer(String playerName) {
    _readyPlayers.add(playerName);
    gameCubit.setPlayersReadyCount(_readyPlayers.length);
    if (_allPlayersReady()) {
      gameCubit.startDiscussion(isHost: true);
    }
  }

  /// The players from the round's roster who are still connected. Departed
  /// players are no longer required to ready up or vote, so a disconnect can
  /// neither deadlock a phase nor leave stale entries that falsely complete it.
  List<String> _activeRoster() {
    final connected = {
      state.playerName,
      ..._connectedClients.values,
      ..._mockPlayers,
    };
    final eliminated = gameCubit.state.eliminatedPlayers.toSet();
    return gameCubit.state.connectedPlayers
        .where((p) => connected.contains(p) && !eliminated.contains(p))
        .toList();
  }

  bool _allPlayersReady() {
    final roster = _activeRoster();
    if (roster.isEmpty) return false;
    return roster.every(_readyPlayers.contains);
  }

  bool _allVotesIn() {
    final roster = _activeRoster();
    if (roster.isEmpty) return false;
    return roster.every((name) => _playerVotes.containsKey(name));
  }

  bool get hasMockPlayers => _mockPlayers.isNotEmpty;

  /// Adds simulated players in debug mode so the host can test the full game
  /// flow on a single device.
  void toggleMockPlayers() {
    if (state.status != MultiplayerStatus.hosting) return;
    if (_mockPlayers.isNotEmpty) {
      _mockPlayers.clear();
    } else {
      const candidates = ['Abebe', 'Sara', 'Dawit'];
      for (final name in candidates) {
        if (name != state.playerName &&
            !_connectedClients.values.contains(name)) {
          _mockPlayers.add(name);
        }
      }
    }
    _broadcastRosterUpdate();
  }

  void submitReady(String playerName) {
    if (state.status == MultiplayerStatus.hosting) {
      for (final mock in _mockPlayers) {
        _readyPlayers.add(mock);
      }
      _addReadyPlayer(playerName);
    } else {
      multiplayerService.sendToHost(NetworkMessage(
        type: NetworkMessageType.action,
        payload: {'action': 'READY', 'playerName': playerName},
      ).encode());
    }
  }

  void submitVote(String voterName, String votedPlayerName) {
    if (state.status == MultiplayerStatus.hosting) {
      _playerVotes[voterName] = votedPlayerName;
      final active = _activeRoster().toSet();
      for (final mock in _mockPlayers) {
        if (active.contains(mock)) {
          _playerVotes[mock] = votedPlayerName;
        }
      }
      if (_allVotesIn()) {
        _tallyVotesAndFinish();
      }
    } else {
      multiplayerService.sendToHost(NetworkMessage(
        type: NetworkMessageType.action,
        payload: {
          'action': 'VOTE',
          'playerName': voterName,
          'votedPlayerName': votedPlayerName,
        },
      ).encode());
    }
  }

  void _broadcastRosterUpdate() {
    final clientNames = [..._connectedClients.values, ..._mockPlayers];
    emit(state.copyWith(connectedPlayers: clientNames));
    
    final fullRoster = [state.playerName, ...clientNames];
    broadcastToClients(NetworkMessage(
      type: NetworkMessageType.action,
      payload: {'action': 'ROSTER_SYNC', 'connectedPlayers': fullRoster},
    ).encode());
  }

  void _tallyVotesAndFinish() {
    if (_votingRoundResolved) return;
    _votingRoundResolved = true;

    final spies = gameCubit.state.spyPlayerNames;
    final eliminated = List<String>.from(gameCubit.state.eliminatedPlayers);
    final eliminatedSet = eliminated.toSet();

    // Only count ballots cast by, and aimed at, players still in the game.
    final validVotes = <String, String>{
      for (final entry in _playerVotes.entries)
        if (!eliminatedSet.contains(entry.key) &&
            !eliminatedSet.contains(entry.value))
          entry.key: entry.value,
    };

    final ejected = computeMajorityVote(validVotes);
    bool wasSpy = false;
    if (ejected != null) {
      eliminated.add(ejected);
      wasSpy = spies.contains(ejected);
    }

    final outcome = GameCubit.evaluateOutcome(
      roster: gameCubit.state.connectedPlayers,
      spies: spies,
      eliminated: eliminated,
    );

    gameCubit.revealRoundResult(
      eliminatedName: ejected,
      wasSpy: wasSpy,
      eliminatedPlayers: eliminated,
      outcome: outcome,
    );

    _playerVotes.clear();
  }

  /// Returns the single player with the most votes, or null when there are no
  /// votes or the top spot is tied. A tie means no one is ejected, so the spy
  /// escapes.
  static String? computeMajorityVote(Map<String, String> votes) {
    if (votes.isEmpty) return null;

    final Map<String, int> counts = {};
    for (final vote in votes.values) {
      counts[vote] = (counts[vote] ?? 0) + 1;
    }

    String? leader;
    int maxVotes = 0;
    bool tied = false;
    counts.forEach((name, count) {
      if (count > maxVotes) {
        maxVotes = count;
        leader = name;
        tied = false;
      } else if (count == maxVotes) {
        tied = true;
      }
    });

    return tied ? null : leader;
  }

  void _handleHostMessage(dynamic message) {
    if (message is String) {
      final networkMessage = NetworkMessage.decode(message);
      if (networkMessage.type == NetworkMessageType.phaseSync) {
        final incomingState = GameState.fromJson(networkMessage.payload);
        gameCubit.syncState(incomingState);
      } else if (networkMessage.type == NetworkMessageType.action) {
        final action = networkMessage.payload['action'];
        if (action == 'ROSTER_SYNC') {
          final roster = List<String>.from(networkMessage.payload['connectedPlayers'] ?? []);
          emit(state.copyWith(connectedPlayers: roster));
        }
      }
    }
  }

  void broadcastToClients(String encodedMessage) {
    multiplayerService.broadcastToClients(_connectedClients.keys, encodedMessage);
  }

  /// Sends each client a [GameState] tailored to what that client is allowed
  /// to know. Secret fields never leave the host for players who shouldn't see
  /// them, so secrecy is enforced by the protocol rather than the UI.
  void _broadcastPhaseSync(GameState gameState) {
    for (final entry in _connectedClients.entries) {
      final redacted = redactStateForClient(entry.value, gameState);
      multiplayerService.sendToClient(
        entry.key,
        NetworkMessage(
          type: NetworkMessageType.phaseSync,
          payload: redacted.toJson(),
        ).encode(),
      );
    }
  }

  /// Strips secret fields a given client must not learn. A spy never receives
  /// the secret word, and no player receives the identities of other spies.
  /// Once the round is over (results phase) full information is revealed.
  static GameState redactStateForClient(String clientName, GameState full) {
    if (full.phase == GamePhase.results) return full;
    final isSpy = full.spyPlayerNames.contains(clientName);
    return full.copyWith(
      secretWord: isSpy ? '' : full.secretWord,
      spyPlayerNames: isSpy ? [clientName] : const [],
    );
  }

  Future<void> stopMultiplayer() async {
    final savedName = state.playerName;
    await _gameSubscription?.cancel();
    _connectedClients.clear();
    _mockPlayers.clear();
    _readyPlayers.clear();
    _playerVotes.clear();
    _votingRoundResolved = false;
    _lastHostPhase = null;
    await multiplayerService.dispose();
    // Guard against the teardown path: close() triggers this cleanup, and the
    // async gaps above can land this emit after the cubit is already closed.
    if (!isClosed) emit(MultiplayerState(playerName: savedName));
  }

  @override
  Future<void> close() async {
    await stopMultiplayer();
    return super.close();
  }
}
