import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_word/features/game/presentation/cubit/game_cubit.dart';
import 'package:hidden_word/features/game/presentation/cubit/game_state.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_cubit.dart';

void main() {
  group('redactStateForClient', () {
    GameState activeRound({required List<String> spies}) => GameState(
          phase: GamePhase.reveal,
          sessionActive: true,
          secretWord: 'Injera',
          spyPlayerNames: spies,
          connectedPlayers: const ['Alice', 'Bob', 'Carol'],
          totalPlayers: 3,
        );

    test('spy never receives the secret word', () {
      final redacted =
          MultiplayerCubit.redactStateForClient('Alice', activeRound(spies: ['Alice']));
      expect(redacted.secretWord, '');
    });

    test('spy only learns of their own spy status, not other spies', () {
      final redacted = MultiplayerCubit.redactStateForClient(
          'Alice', activeRound(spies: ['Alice', 'Bob']));
      expect(redacted.spyPlayerNames, ['Alice']);
    });

    test('non-spy receives the word but no spy identities', () {
      final redacted = MultiplayerCubit.redactStateForClient(
          'Carol', activeRound(spies: ['Alice', 'Bob']));
      expect(redacted.secretWord, 'Injera');
      expect(redacted.spyPlayerNames, isEmpty);
    });

    test('results phase reveals full information to everyone', () {
      final full = activeRound(spies: ['Alice']).copyWith(
        phase: GamePhase.results,
      );
      final redacted = MultiplayerCubit.redactStateForClient('Alice', full);
      expect(redacted.secretWord, 'Injera');
      expect(redacted.spyPlayerNames, ['Alice']);
    });
  });

  group('computeMajorityVote', () {
    test('no votes yields no result', () {
      expect(MultiplayerCubit.computeMajorityVote(const {}), isNull);
    });

    test('a clear plurality wins', () {
      final result = MultiplayerCubit.computeMajorityVote(const {
        'Alice': 'Bob',
        'Carol': 'Bob',
        'Dave': 'Carol',
      });
      expect(result, 'Bob');
    });

    test('a tie for the lead means no one is ejected', () {
      final result = MultiplayerCubit.computeMajorityVote(const {
        'Alice': 'Bob',
        'Carol': 'Dave',
      });
      expect(result, isNull);
    });

    test('a single vote decides', () {
      expect(
        MultiplayerCubit.computeMajorityVote(const {'Alice': 'Bob'}),
        'Bob',
      );
    });
  });

  group('evaluateOutcome', () {
    const roster = ['Alice', 'Bob', 'Carol', 'Dave'];

    test('game continues while spies are outnumbered', () {
      final outcome = GameCubit.evaluateOutcome(
        roster: roster,
        spies: const ['Alice'],
        eliminated: const [],
      );
      expect(outcome, GameOutcome.continueGame);
    });

    test('citizens win once the last spy is ejected', () {
      final outcome = GameCubit.evaluateOutcome(
        roster: roster,
        spies: const ['Alice'],
        eliminated: const ['Alice'],
      );
      expect(outcome, GameOutcome.spiesCaught);
    });

    test('citizens win only when ALL spies are out', () {
      final outcome = GameCubit.evaluateOutcome(
        roster: roster,
        spies: const ['Alice', 'Bob'],
        eliminated: const ['Alice'],
      );
      expect(outcome, GameOutcome.continueGame);
    });

    test('spies win when they reach parity with citizens', () {
      // Ejecting two citizens leaves 1 spy vs 1 citizen.
      final outcome = GameCubit.evaluateOutcome(
        roster: roster,
        spies: const ['Alice'],
        eliminated: const ['Bob', 'Carol'],
      );
      expect(outcome, GameOutcome.spiesWin);
    });

    test('catching all spies beats a simultaneous parity check', () {
      final outcome = GameCubit.evaluateOutcome(
        roster: roster,
        spies: const ['Alice', 'Bob'],
        eliminated: const ['Alice', 'Bob'],
      );
      expect(outcome, GameOutcome.spiesCaught);
    });
  });

  group('GameCubit.init spyCount', () {
    test('assigns requested number of spies and clamps to leave at least 1 innocent', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final cubit = GameCubit();
      addTearDown(() => cubit.close());

      await cubit.init(
        4,
        connectedPlayers: const ['Host', 'Bob', 'Carol', 'Dave'],
        spyCount: 2,
      );
      expect(cubit.state.spyPlayerNames.length, 2);
      expect(cubit.state.spyCount, 2);

      // Requesting more spies than players-1 still leaves at least 1 innocent.
      await cubit.init(
        3,
        connectedPlayers: const ['Host', 'Bob', 'Carol'],
        spyCount: 5,
      );
      expect(cubit.state.spyPlayerNames.length, 2);
      expect(cubit.state.spyCount, 2);
    });
  });
}
