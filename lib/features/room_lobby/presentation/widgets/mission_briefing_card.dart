import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hidden_word/core/style/app_colors.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_state.dart';
import 'package:hidden_word/l10n/app_localizations.dart';

class MissionBriefingCard extends StatelessWidget {
  final TextEditingController roomNameController;
  final MultiplayerState netState;
  final VoidCallback onStartHosting;
  final VoidCallback? onStopHosting;

  const MissionBriefingCard({
    super.key,
    required this.roomNameController,
    required this.netState,
    required this.onStartHosting,
    this.onStopHosting,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canEdit = netState.status != MultiplayerStatus.connecting;
    final roomName = roomNameController.text.trim();
    final canStartHosting = canEdit && roomName.isNotEmpty;
    final isAlreadyHosting = netState.status == MultiplayerStatus.hosting;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.missionBriefing,
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: Colors.white.withOpacity(0.4),
                    letterSpacing: 2,
                  ),
                ),
                Icon(
                  Icons.assignment_turned_in_rounded,
                  size: 16,
                  color: AppColors.primaryPink.withOpacity(0.5),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFieldLabel(
                  l10n.roomIdentifier,
                  AppColors.primaryPink.withOpacity(0.5),
                ),
                const SizedBox(height: 8),
                _buildTextField(
                  roomNameController,
                  canEdit,
                  AppColors.primaryPink.withOpacity(0.8),
                ),

                const SizedBox(height: 14),
                _buildHostingButton(canStartHosting, isAlreadyHosting, l10n),
                if (isAlreadyHosting && onStopHosting != null) ...[
                  const SizedBox(height: 10),
                  _buildStopButton(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label, Color color) {
    return Text(
      label,
      style: GoogleFonts.manrope(
        fontSize: 10,
        fontWeight: FontWeight.w900,
        color: color,
        letterSpacing: 1,
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    bool enabled,
    Color focusColor,
  ) {
    return TextField(
      controller: controller,
      enabled: enabled,
      style: GoogleFonts.epilogue(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w900,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: Colors.black.withOpacity(0.2),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: focusColor),
        ),
      ),
    );
  }

  Widget _buildHostingButton(
    bool canStartHosting,
    bool isAlreadyHosting,
    AppLocalizations l10n,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: canStartHosting
              ? AppColors.primaryRed
              : Colors.white.withOpacity(0.05),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: canStartHosting ? onStartHosting : null,
        child: Text(
          isAlreadyHosting
              ? l10n.updateMissionIdentity
              : l10n.initializeBroadcast,
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildStopButton() {
    return SizedBox(
      width: double.infinity,
      height: 42,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.redAccent.shade100,
          side: BorderSide(color: Colors.redAccent.withOpacity(0.35)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onStopHosting,
        icon: const Icon(Icons.stop_circle_outlined, size: 18),
        label: Text(
          'CLOSE ROOM',
          style: GoogleFonts.manrope(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
