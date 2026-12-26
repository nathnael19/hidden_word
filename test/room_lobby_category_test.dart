import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_word/core/game/lobby_category_mapping.dart';
import 'package:hidden_word/features/game/presentation/cubit/game_cubit.dart';
import 'package:hidden_word/features/home/presentation/cubit/home_cubit.dart';
import 'package:hidden_word/features/multiplayer/domain/services/multiplayer_service.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_cubit.dart';
import 'package:hidden_word/features/room_lobby/presentation/cubit/room_lobby_cubit.dart';
import 'package:hidden_word/features/room_lobby/presentation/pages/room_lobby_page.dart';
import 'package:hidden_word/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:hidden_word/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Host can select multiple categories in RoomLobbyPage', (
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
    final roomLobby = RoomLobbyCubit();
    final home = HomeCubit();
    addTearDown(() async {
      await home.close();
      await roomLobby.close();
      await mp.close();
      await game.close();
      await settings.close();
    });

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<SettingsCubit>.value(value: settings),
          BlocProvider<GameCubit>.value(value: game),
          BlocProvider<MultiplayerCubit>.value(value: mp),
          BlocProvider<RoomLobbyCubit>.value(value: roomLobby),
          BlocProvider<HomeCubit>.value(value: home),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: RoomLobbyPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(roomLobby.state.selectedCategories, ['food', 'culture']);
    expect(find.byKey(const Key('category_chip_food')), findsOneWidget);
    expect(find.byKey(const Key('category_chip_drinks')), findsOneWidget);
    expect(find.byKey(const Key('category_chip_animals')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('category_chip_drinks')));
    await tester.tap(find.byKey(const Key('category_chip_drinks')));
    await tester.pump();
    expect(roomLobby.state.selectedCategories, ['food', 'culture', 'drinks']);

    await tester.ensureVisible(find.byKey(const Key('category_chip_food')));
    await tester.tap(find.byKey(const Key('category_chip_food')));
    await tester.pump();
    expect(roomLobby.state.selectedCategories, ['culture', 'drinks']);

    // Deselecting down to 1 keeps the last category selected.
    await tester.ensureVisible(find.byKey(const Key('category_chip_culture')));
    await tester.tap(find.byKey(const Key('category_chip_culture')));
    await tester.pump();
    expect(roomLobby.state.selectedCategories, ['drinks']);

    await tester.ensureVisible(find.byKey(const Key('category_chip_drinks')));
    await tester.tap(find.byKey(const Key('category_chip_drinks')));
    await tester.pump();
    expect(roomLobby.state.selectedCategories, ['drinks']);
  });

  test('resolveCategoryIdsFromLobby handles ids and legacy labels', () {
    expect(
      resolveCategoryIdsFromLobby(['food', 'drinks', 'animals']),
      ['food', 'drinks', 'animals'],
    );
    expect(
      resolveCategoryIdsFromLobby(['Traditional Food', 'Heritage Sites']),
      ['food', 'places'],
    );
    expect(resolveCategoryIdsFromLobby([]), ['food']);
  });
}
