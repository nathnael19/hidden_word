import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hidden_word/core/style/app_colors.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_state.dart';
import 'package:hidden_word/l10n/app_localizations.dart';

class StartMissionButton extends StatelessWidget {
  static const int minPlayersToStart = 3;

  final MultiplayerState netState;
  final VoidCallback onStartTap;

  const StartMissionButton({
    super.key,
    required this.netState,
    required this.onStartTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final int totalPlayers = netState.connectedPlayers.length + 1;
    final bool hasEnoughPlayers = totalPlayers >= minPlayersToStart;
    final bool canStart =
        netState.status == MultiplayerStatus.hosting && hasEnoughPlayers;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: canStart
                  ? AppColors.primaryRed
                  : Colors.white.withOpacity(0.05),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              shadowColor: AppColors.primaryRed.withOpacity(0.5),
            ),
            onPressed: canStart ? onStartTap : null,
            child: Text(
              l10n.beginMission,
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          netState.status == MultiplayerStatus.hosting && !hasEnoughPlayers
              ? l10n.minPlayersRequirement(totalPlayers)
              : l10n.briefingRequirement,
          textAlign: TextAlign.center,
          style: GoogleFonts.manrope(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            color: Colors.white.withOpacity(0.2),
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}
