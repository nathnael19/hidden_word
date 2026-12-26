import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hidden_word/core/style/app_colors.dart';
import 'package:hidden_word/features/game/presentation/cubit/game_cubit.dart';
import 'package:hidden_word/features/game/presentation/cubit/game_state.dart';
import 'package:hidden_word/features/game/presentation/pages/discussion_page.dart';
import 'package:hidden_word/features/game/presentation/pages/results_page.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_cubit.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_state.dart';
import 'package:hidden_word/l10n/app_localizations.dart';

class RoundResultPage extends StatelessWidget {
  const RoundResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.obsidian,
      body: BlocConsumer<GameCubit, GameState>(
        listener: (context, state) {
          if (state.phase == GamePhase.discussion) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const DiscussionPage()),
            );
          } else if (state.phase == GamePhase.results) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ResultsPage()),
            );
          }
        },
        builder: (context, state) {
          final mp = context.watch<MultiplayerCubit>().state;
          final isHost = mp.status == MultiplayerStatus.hosting;
          final localEjected = state.lastEliminatedName == mp.playerName;

          return SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 16.0,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.roundResultTitle,
                      style: GoogleFonts.epilogue(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.gold,
                        letterSpacing: 3.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildEjectionCard(state, l10n),
                    if (localEjected) ...[
                      const SizedBox(height: 16),
                      Text(
                        l10n.youWereEjected,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          color: AppColors.onSurface.withOpacity(0.5),
                          height: 1.45,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    _buildAction(context, state, isHost, l10n),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEjectionCard(GameState state, AppLocalizations l10n) {
    final ejectedName = state.lastEliminatedName;
    final noEjection = ejectedName == null;
    final wasSpy = state.lastEliminatedWasSpy;
    final accent = noEjection
        ? AppColors.gold
        : (wasSpy ? Colors.greenAccent : AppColors.primaryRed);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: accent.withOpacity(0.2), width: 2),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.1),
            blurRadius: 32,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            noEjection
                ? Icons.help_outline_rounded
                : (wasSpy ? Icons.verified_user_rounded : Icons.person_off_rounded),
            size: 44,
            color: accent,
          ),
          const SizedBox(height: 12),
          if (noEjection)
            Text(
              l10n.noOneEjected,
              textAlign: TextAlign.center,
              style: GoogleFonts.epilogue(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.onSurface,
              ),
            )
          else ...[
            Text(
              l10n.playerEjected,
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: AppColors.onSurface.withOpacity(0.4),
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              wasSpy
                  ? l10n.ejectedWasSpy(ejectedName)
                  : l10n.ejectedWasInnocent(ejectedName),
              textAlign: TextAlign.center,
              style: GoogleFonts.epilogue(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: accent,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAction(
    BuildContext context,
    GameState state,
    bool isHost,
    AppLocalizations l10n,
  ) {
    if (!isHost) {
      return Column(
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.gold),
            strokeWidth: 2,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.waitingForHostRound,
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.gold.withOpacity(0.8),
            ),
          ),
        ],
      );
    }

    final isFinal = state.gameOver;
    return GestureDetector(
      onTap: () {
        final cubit = context.read<GameCubit>();
        if (isFinal) {
          cubit.declareWinner(citizensWin: state.citizensWin);
        } else {
          cubit.startNextRound(isHost: true);
        }
      },
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          color: isFinal ? AppColors.gold : AppColors.primaryRed,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(
            isFinal ? l10n.seeFinalResult : l10n.continueToDiscussion,
            style: GoogleFonts.epilogue(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: isFinal ? Colors.black : Colors.white,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}
