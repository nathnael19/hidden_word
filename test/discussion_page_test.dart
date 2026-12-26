import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_word/features/game/presentation/cubit/game_cubit.dart';
import 'package:hidden_word/features/game/presentation/cubit/game_state.dart';
import 'package:hidden_word/features/game/presentation/pages/discussion_page.dart';
import 'package:hidden_word/features/multiplayer/domain/services/multiplayer_service.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_cubit.dart';
import 'package:hidden_word/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:hidden_word/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('DiscussionPage hides ejected players and updates online count', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'settings_player_name': 'HOST'});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsCubit(sharedPreferences: prefs);
    final game = GameCubit();
    final mp = MultiplayerCubit(
      gameCubit: game,
      multiplayerService: MultiplayerService(),
      settingsCubit: settings,
    );
    addTearDown(() async {
      await mp.close();
      await game.close();
      await settings.close();
    });

    game.syncState(
      const GameState(
        phase: GamePhase.discussion,
        sessionActive: true,
        connectedPlayers: ['HOST', 'Abebe', 'Sara', 'Dawit'],
        eliminatedPlayers: ['Abebe'],
        secretWord: 'Injera',
        totalPlayers: 4,
        timerSeconds: 60,
        discussionDurationSeconds: 60,
      ),
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<GameCubit>.value(value: game),
          BlocProvider<MultiplayerCubit>.value(value: mp),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DiscussionPage(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('3 Online'), findsOneWidget);
    expect(find.text('HOST'), findsOneWidget);
    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('Dawit'), findsOneWidget);
    expect(find.text('Abebe'), findsNothing);
  });

  testWidgets(
    'DiscussionPage never shows secret word when host is a spy',
    (tester) async {
      SharedPreferences.setMockInitialValues({'settings_player_name': 'HOST'});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsCubit(sharedPreferences: prefs);
      final game = GameCubit();
      final mp = MultiplayerCubit(
        gameCubit: game,
        multiplayerService: MultiplayerService(),
        settingsCubit: settings,
      );
      addTearDown(() async {
        await mp.close();
        await game.close();
        await settings.close();
      });

      game.syncState(
        const GameState(
          phase: GamePhase.discussion,
          sessionActive: true,
          connectedPlayers: ['HOST', 'Abebe', 'Sara', 'Dawit'],
          spyPlayerNames: ['HOST', 'Abebe'],
          secretWord: 'Injera',
          totalPlayers: 4,
          timerSeconds: 60,
          discussionDurationSeconds: 60,
          isPeeking: true,
        ),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<GameCubit>.value(value: game),
            BlocProvider<MultiplayerCubit>.value(value: mp),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: DiscussionPage(),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Injera'), findsNothing);
      expect(find.text('YOU ARE THE SPY!'), findsOneWidget);
      expect(find.text('???'), findsOneWidget);
    },
  );

  testWidgets(
    'DiscussionPage shows secret word to innocent host without revealing spies',
    (tester) async {
      SharedPreferences.setMockInitialValues({'settings_player_name': 'HOST'});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsCubit(sharedPreferences: prefs);
      final game = GameCubit();
      final mp = MultiplayerCubit(
        gameCubit: game,
        multiplayerService: MultiplayerService(),
        settingsCubit: settings,
      );
      addTearDown(() async {
        await mp.close();
        await game.close();
        await settings.close();
      });

      game.syncState(
        const GameState(
          phase: GamePhase.discussion,
          sessionActive: true,
          connectedPlayers: ['HOST', 'Abebe', 'Sara', 'Dawit'],
          spyPlayerNames: ['Sara'],
          secretWord: 'Injera',
          totalPlayers: 4,
          timerSeconds: 60,
          discussionDurationSeconds: 60,
          isPeeking: true,
        ),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<GameCubit>.value(value: game),
            BlocProvider<MultiplayerCubit>.value(value: mp),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: DiscussionPage(),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Injera'), findsOneWidget);
      expect(find.text('YOU ARE THE SPY!'), findsNothing);
    },
  );
}
