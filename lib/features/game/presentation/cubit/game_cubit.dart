import 'dart:async';
import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'game_state.dart';
import 'package:hidden_word/features/game/data/repositories/word_repository.dart';

class GameCubit extends Cubit<GameState> {
  Timer? _gameTimer;

  GameCubit() : super(const GameState());

  /// Builds a roster for spy selection and voting labels. Uses [connectedPlayers]
  /// as the authoritative source.
  static List<String> _resolveRoster(int playersCount, List<String> connectedPlayers) {
    if (connectedPlayers.isNotEmpty) return List<String>.from(connectedPlayers);
    return const [];
  }

  /// Initialises the game. Fetches a random word from [categoryId].
  Future<void> init(
    int playersCount, {
    dynamic categoryId = 'food',
    List<String>? spyPlayerNamesOverride,
    List<String> connectedPlayers = const [],
    int spyCount = 1,
    int discussionDurationSeconds = 90,
  }) async {
    final roster = _resolveRoster(playersCount, connectedPlayers);
    final effectiveCount = roster.isNotEmpty ? roster.length : playersCount;
    final secretWord = await WordRepository.pickRandomWord(categoryId);

    List<String> spies;
    if (spyPlayerNamesOverride != null && spyPlayerNamesOverride.isNotEmpty) {
      spies = List<String>.from(spyPlayerNamesOverride);
    } else if (roster.isEmpty) {
      spies = const [];
    } else {
      final maxSpies = roster.length > 1 ? roster.length - 1 : 1;
      final k = spyCount.clamp(1, maxSpies);
      final shuffled = List<String>.from(roster)..shuffle(Random());
      spies = shuffled.take(k).toList();
    }

    final List<String> categoryIds = categoryId is List 
        ? List<String>.from(categoryId) 
        : [categoryId.toString()];

    emit(GameState(
      totalPlayers: effectiveCount,
      currentPlayerIndex: 1,
      phase: GamePhase.reveal,
      isRevealed: false,
      isReady: false,
      isVotingReady: false,
      secretWord: secretWord,
      spyCaught: false,
      spyPlayerNames: spies,
      connectedPlayers: roster,
      sessionActive: true,
      categoryIds: categoryIds,
      spyCount: spies.length,
      discussionDurationSeconds: discussionDurationSeconds,
      playersReadyCount: 0,
    ));
  }

  void toggleReveal() {
    emit(state.copyWith(isRevealed: !state.isRevealed));
  }

  void markAsReady() {
    emit(state.copyWith(isReady: true));
  }

  void setPlayersReadyCount(int count) {
    emit(state.copyWith(playersReadyCount: count));
  }

  void startDiscussion({bool isHost = false}) {
    _gameTimer?.cancel();
    emit(state.copyWith(
      phase: GamePhase.discussion,
      timerSeconds: state.discussionDurationSeconds,
      playersReadyCount: 0,
    ));

    if (isHost) {
      _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        final s = state;
        if (s.phase != GamePhase.discussion) {
          timer.cancel();
          return;
        }
        if (s.timerSeconds > 0) {
          final next = s.timerSeconds - 1;
          emit(state.copyWith(timerSeconds: next));
          if (next == 0) {
            timer.cancel();
            startVoting(isHost: true);
          }
        }
      });
    }
  }

  void startVoting({bool isHost = false}) {
    _gameTimer?.cancel();
    emit(state.copyWith(
      phase: GamePhase.voting,
      timerSeconds: 45,
      isVotingReady: false,
      clearVotedPlayer: true,
    ));

    if (isHost) {
      _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        final s = state;
        if (s.phase != GamePhase.voting) {
          timer.cancel();
          return;
        }
        if (s.timerSeconds > 0) {
          final next = s.timerSeconds - 1;
          emit(state.copyWith(timerSeconds: next));
        } else {
          timer.cancel();
        }
      });
    }
  }

  void selectVote(int index) {
    emit(state.copyWith(
      votedPlayerIndex: index,
      isVotingReady: true,
    ));
  }

  /// Shows the per-round elimination reveal: who (if anyone) was voted out and
  /// whether they were a spy. [outcome] decides whether the game continues.
  void revealRoundResult({
    required String? eliminatedName,
    required bool wasSpy,
    required List<String> eliminatedPlayers,
    required GameOutcome outcome,
  }) {
    _gameTimer?.cancel();
    emit(state.copyWith(
      phase: GamePhase.roundResult,
      eliminatedPlayers: eliminatedPlayers,
      lastEliminatedName: eliminatedName,
      clearLastEliminated: eliminatedName == null,
      lastEliminatedWasSpy: wasSpy,
      majorityVotedName: eliminatedName,
      gameOver: outcome != GameOutcome.continueGame,
      citizensWin: outcome == GameOutcome.spiesCaught,
      isVotingReady: false,
      clearVotedPlayer: true,
    ));
  }

  /// Starts another discussion → voting round with the survivors. Players who
  /// were already eliminated stay out.
  void startNextRound({bool isHost = false}) {
    startDiscussion(isHost: isHost);
  }

  /// Moves to the terminal results screen with the decided winner.
  void declareWinner({required bool citizensWin}) {
    _gameTimer?.cancel();
    emit(state.copyWith(
      phase: GamePhase.results,
      gameOver: true,
      citizensWin: citizensWin,
      spyCaught: citizensWin,
    ));
  }

  /// Pure win-condition evaluation given the full [roster], the [spies], and
  /// who has been [eliminated] so far. Citizens win once every spy is out;
  /// spies win when they can no longer be out-voted (spies >= citizens left).
  static GameOutcome evaluateOutcome({
    required List<String> roster,
    required List<String> spies,
    required List<String> eliminated,
  }) {
    final remainingSpies =
        spies.where((s) => !eliminated.contains(s)).length;
    final remainingCitizens = roster
        .where((p) => !eliminated.contains(p) && !spies.contains(p))
        .length;

    if (remainingSpies == 0) return GameOutcome.spiesCaught;
    if (remainingSpies >= remainingCitizens) return GameOutcome.spiesWin;
    return GameOutcome.continueGame;
  }

  /// Clears any prior round back to a fresh, inactive session. A client calls
  /// this before joining so the join screen's `sessionActive` false→true gate
  /// re-arms — otherwise a second game (where `sessionActive` is still true
  /// from the last one) would never trigger navigation into the new session.
  void resetSession() {
    _gameTimer?.cancel();
    emit(const GameState());
  }

  Future<void> resetGame() async {
    await init(
      state.totalPlayers,
      categoryId: state.categoryIds,
      connectedPlayers: state.connectedPlayers,
      spyCount: state.spyCount,
      discussionDurationSeconds: state.discussionDurationSeconds,
    );
  }

  void togglePeeking() {
    emit(state.copyWith(isPeeking: !state.isPeeking));
  }

  /// Applies a host-authoritative state to a client. Fields that represent this
  /// device's own private UI choices (reveal toggle, ready, peeking, vote
  /// selection) are preserved while the phase is unchanged, so the host's
  /// per-second broadcasts don't wipe out the local player's interactions. On a
  /// phase change the incoming state is taken as-is, giving every round a fresh
  /// local slate.
  void syncState(GameState incomingState) {
    if (incomingState.phase != state.phase) {
      emit(incomingState);
      return;
    }
    emit(incomingState.copyWith(
      isRevealed: state.isRevealed,
      isReady: state.isReady,
      isPeeking: state.isPeeking,
      isVotingReady: state.isVotingReady,
      votedPlayerIndex: state.votedPlayerIndex,
    ));
  }

  @override
  Future<void> close() {
    _gameTimer?.cancel();
    return super.close();
  }
}
