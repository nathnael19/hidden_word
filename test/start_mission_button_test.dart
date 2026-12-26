import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_state.dart';
import 'package:hidden_word/features/room_lobby/presentation/widgets/start_mission_button.dart';
import 'package:hidden_word/l10n/app_localizations.dart';

void main() {
  Widget buildSubject({
    required MultiplayerState netState,
    required VoidCallback onStartTap,
  }) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: StartMissionButton(
          netState: netState,
          onStartTap: onStartTap,
        ),
      ),
    );
  }

  testWidgets('disables start button when hosting with fewer than 3 players', (
    tester,
  ) async {
    var tapped = false;

    // 1 player (host only)
    await tester.pumpWidget(
      buildSubject(
        netState: const MultiplayerState(
          status: MultiplayerStatus.hosting,
          playerName: 'Host',
          connectedPlayers: [],
        ),
        onStartTap: () => tapped = true,
      ),
    );
    await tester.pumpAndSettle();

    var button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);
    expect(find.text('NEED AT LEAST 3 PLAYERS TO START (1/3)'), findsOneWidget);

    await tester.tap(find.byType(ElevatedButton));
    expect(tapped, isFalse);

    // 2 players (host + 1 connected player)
    await tester.pumpWidget(
      buildSubject(
        netState: const MultiplayerState(
          status: MultiplayerStatus.hosting,
          playerName: 'Host',
          connectedPlayers: ['Player 2'],
        ),
        onStartTap: () => tapped = true,
      ),
    );
    await tester.pumpAndSettle();

    button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);
    expect(find.text('NEED AT LEAST 3 PLAYERS TO START (2/3)'), findsOneWidget);

    await tester.tap(find.byType(ElevatedButton));
    expect(tapped, isFalse);
  });

  testWidgets('enables start button when hosting with at least 3 players', (
    tester,
  ) async {
    var tapped = false;

    await tester.pumpWidget(
      buildSubject(
        netState: const MultiplayerState(
          status: MultiplayerStatus.hosting,
          playerName: 'Host',
          connectedPlayers: ['Player 2', 'Player 3'],
        ),
        onStartTap: () => tapped = true,
      ),
    );
    await tester.pumpAndSettle();

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNotNull);
    expect(find.text('WAITING FOR EVERYONE TO BE READY'), findsOneWidget);

    await tester.tap(find.byType(ElevatedButton));
    expect(tapped, isTrue);
  });
}
