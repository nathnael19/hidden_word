import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:hidden_word/features/game/presentation/cubit/game_cubit.dart';
import 'package:hidden_word/features/game/presentation/cubit/game_state.dart';
import 'package:hidden_word/features/multiplayer/data/models/network_message.dart';
import 'package:hidden_word/features/multiplayer/domain/services/multiplayer_service.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_cubit.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_state.dart';
import 'package:hidden_word/features/settings/presentation/cubit/settings_cubit.dart';

class _FakeWebSocketChannel implements WebSocketChannel {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// A [MultiplayerService] with all networking stubbed out, so the cubit's
/// host-side coordination logic (ready / vote / roster) can be exercised
/// without sockets, mDNS, or a real WebSocket server.
class FakeMultiplayerService extends MultiplayerService {
  final List<String> broadcasts = [];
  Function(WebSocketChannel, dynamic)? onClientMessageCallback;

  @override
  Future<Map<String, dynamic>> startServer({
    required String roomName,
    required Function(WebSocketChannel, dynamic) onClientMessage,
    required Function(WebSocketChannel) onClientDisconnected,
  }) async {
    onClientMessageCallback = onClientMessage;
    return {'ip': '0.0.0.0', 'port': MultiplayerService.kWebSocketPort};
  }

  @override
  void broadcastToClients(Iterable<WebSocketChannel> clients, String message) {
    broadcasts.add(message);
  }

  @override
  void sendToClient(WebSocketChannel client, String message) {}

  @override
  void sendToHost(String message) {}

  @override
  Future<void> stopServer() async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GameCubit.resetSession', () {
    test('returns to a fresh, inactive session so the join gate re-arms', () {
      final cubit = GameCubit();
      addTearDown(cubit.close);

      // Simulate a finished game still marked active.
      cubit.syncState(const GameState(
        phase: GamePhase.results,
        sessionActive: true,
        connectedPlayers: ['HOST', 'C1'],
        secretWord: 'Injera',
      ));
      expect(cubit.state.sessionActive, isTrue);

      cubit.resetSession();

      expect(cubit.state.sessionActive, isFalse);
      expect(cubit.state.phase, GamePhase.reveal);
      expect(cubit.state, const GameState());
    });
  });

  group('host-side connection coordination', () {
    late SettingsCubit settings;
    late GameCubit game;
    late FakeMultiplayerService service;
    late MultiplayerCubit mp;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'settings_player_name': 'HOST'});
      final prefs = await SharedPreferences.getInstance();
      settings = SettingsCubit(sharedPreferences: prefs);
      game = GameCubit();
      service = FakeMultiplayerService();
      mp = MultiplayerCubit(
        gameCubit: game,
        multiplayerService: service,
        settingsCubit: settings,
      );
    });

    tearDown(() async {
      await mp.close();
      await game.close();
      await settings.close();
    });

    test('host uses its configured player name', () {
      expect(mp.state.playerName, 'HOST');
    });

    test('host readying up the full roster advances to discussion', () async {
      await mp.startHosting('room');
      expect(mp.state.status, MultiplayerStatus.hosting);

      // Host-only roster for the round.
      game.syncState(const GameState(
        phase: GamePhase.reveal,
        sessionActive: true,
        connectedPlayers: ['HOST'],
        secretWord: 'Injera',
        totalPlayers: 1,
      ));

      mp.submitReady('HOST');

      expect(game.state.phase, GamePhase.discussion);
    });

    test('host vote against the spy tallies, ejects, and ends the round',
        () async {
      await mp.startHosting('room');

      // Seed a live voting round: host + one spy client, timer still running so
      // the host subscription does not auto-resolve before the vote is cast.
      game.syncState(const GameState(
        phase: GamePhase.voting,
        sessionActive: true,
        connectedPlayers: ['HOST', 'C1'],
        spyPlayerNames: ['C1'],
        secretWord: 'Injera',
        totalPlayers: 2,
        timerSeconds: 45,
      ));

      mp.submitVote('HOST', 'C1');

      expect(game.state.phase, GamePhase.roundResult);
      expect(game.state.lastEliminatedName, 'C1');
      expect(game.state.lastEliminatedWasSpy, isTrue);
      expect(game.state.eliminatedPlayers, contains('C1'));
      expect(game.state.gameOver, isTrue);
      expect(game.state.citizensWin, isTrue);
    });

    test('resetGame after results returns to reveal and clears ready flags',
        () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      await mp.startHosting('room');
      mp.toggleMockPlayers();

      game.syncState(const GameState(
        phase: GamePhase.reveal,
        sessionActive: true,
        connectedPlayers: ['HOST', 'Abebe'],
        secretWord: 'Injera',
        totalPlayers: 2,
      ));
      mp.submitReady('HOST');
      expect(game.state.phase, GamePhase.discussion);

      game.declareWinner(citizensWin: true);
      expect(game.state.phase, GamePhase.results);

      await game.resetGame();

      expect(game.state.phase, GamePhase.reveal);
      expect(game.state.sessionActive, isTrue);
      expect(game.state.gameOver, isFalse);
      expect(game.state.eliminatedPlayers, isEmpty);
      expect(game.state.playersReadyCount, 0);
    });

    test(
        'real multiplayer majority vote ejects player and keeps them eliminated in next discussion',
        () async {
      await mp.startHosting('room');
      final onMsg = service.onClientMessageCallback!;

      final c1 = _FakeWebSocketChannel();
      final c2 = _FakeWebSocketChannel();
      final c3 = _FakeWebSocketChannel();

      for (final entry in [(c1, 'P1'), (c2, 'P2'), (c3, 'P3')]) {
        onMsg(
          entry.$1,
          NetworkMessage(
            type: NetworkMessageType.action,
            payload: {'action': 'JOIN', 'playerName': entry.$2},
          ).encode(),
        );
      }

      expect(mp.hasMockPlayers, isFalse);
      expect(mp.state.connectedPlayers, ['P1', 'P2', 'P3']);

      // 4 real players: HOST, P1, P2, P3 (P3 is spy; P1 gets majority votes).
      game.syncState(const GameState(
        phase: GamePhase.voting,
        sessionActive: true,
        connectedPlayers: ['HOST', 'P1', 'P2', 'P3'],
        spyPlayerNames: ['P3'],
        secretWord: 'Injera',
        totalPlayers: 4,
        timerSeconds: 45,
      ));

      // HOST, P2, P3 vote for P1; P1 votes for P2.
      mp.submitVote('HOST', 'P1');
      onMsg(
        c1,
        NetworkMessage(
          type: NetworkMessageType.action,
          payload: {'action': 'VOTE', 'playerName': 'P1', 'votedPlayerName': 'P2'},
        ).encode(),
      );
      onMsg(
        c2,
        NetworkMessage(
          type: NetworkMessageType.action,
          payload: {'action': 'VOTE', 'playerName': 'P2', 'votedPlayerName': 'P1'},
        ).encode(),
      );
      onMsg(
        c3,
        NetworkMessage(
          type: NetworkMessageType.action,
          payload: {'action': 'VOTE', 'playerName': 'P3', 'votedPlayerName': 'P1'},
        ).encode(),
      );

      expect(game.state.phase, GamePhase.roundResult);
      expect(game.state.lastEliminatedName, 'P1');
      expect(game.state.lastEliminatedWasSpy, isFalse);
      expect(game.state.eliminatedPlayers, ['P1']);
      expect(game.state.gameOver, isFalse);

      game.startNextRound(isHost: true);
      expect(game.state.phase, GamePhase.discussion);
      expect(game.state.eliminatedPlayers, ['P1']);
    });
  });
}
