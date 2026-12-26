import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hidden_word/core/style/app_colors.dart';
import 'package:hidden_word/features/game/presentation/cubit/game_cubit.dart';
import 'package:hidden_word/features/game/presentation/cubit/game_state.dart';
import 'package:hidden_word/features/game/presentation/pages/voting_page.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_cubit.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_state.dart';
import 'package:hidden_word/l10n/app_localizations.dart';

class DiscussionPage extends StatelessWidget {
  const DiscussionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.obsidian,
      appBar: _buildAppBar(context, l10n),
      body: BlocConsumer<GameCubit, GameState>(
        listener: (context, state) {
          if (state.phase == GamePhase.voting) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const VotingPage()),
            );
          }
        },
        builder: (context, state) {
          final mpState = context.watch<MultiplayerCubit>().state;
          final isHost =
              mpState.status == MultiplayerStatus.hosting ||
              mpState.status == MultiplayerStatus.initial;
          return Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    _buildPhaseHeader(l10n),
                    const SizedBox(height: 36),
                    _buildTimerSection(context, state, l10n),
                    if (isHost) ...[
                      const SizedBox(height: 20),
                      _buildSkipToVotingButton(context),
                    ],
                    const SizedBox(height: 36),
                    _buildActivePlayersSection(context, state, l10n),
                    const SizedBox(height: 120), // Placeholder for bottom bar
                  ],
                ),
              ),
              // Peeking Bottom Sheet logic
              _buildPeekingToolbar(context, state, mpState, l10n),
            ],
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      title: _SmallBoxedTitle(text: l10n.secretWord),
      actions: [_buildLiveSessionPill(l10n), const SizedBox(width: 16)],
    );
  }

  Widget _buildLiveSessionPill(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer_outlined,
            size: 14,
            color: AppColors.primaryRed.withOpacity(0.8),
          ),
          const SizedBox(width: 6),
          Text(
            l10n.liveSession,
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppColors.onSurface,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhaseHeader(AppLocalizations l10n) {
    return Column(
      children: [
        Text(
          l10n.discussionPhase,
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: AppColors.onSurface.withOpacity(0.4),
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.whoIsTheSpy,
          style: GoogleFonts.epilogue(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: AppColors.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildSkipToVotingButton(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () {
        context.read<GameCubit>().startVoting(isHost: true);
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.gold,
        side: BorderSide(color: AppColors.gold.withOpacity(0.45)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: const Icon(Icons.skip_next_rounded, size: 18),
      label: Text(
        'GO TO VOTING',
        style: GoogleFonts.manrope(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildTimerSection(
    BuildContext context,
    GameState state,
    AppLocalizations l10n,
  ) {
    final seconds = state.timerSeconds;
    final minutes = (seconds / 60).floor();
    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');
    final totalDiscussionTime =
        state.discussionDurationSeconds > 0 ? state.discussionDurationSeconds : 90;
    final progress = (seconds / totalDiscussionTime).clamp(0.0, 1.0);

    final screenWidth = MediaQuery.of(context).size.width;
    final timerSize = screenWidth < 360 ? 180.0 : 220.0;
    final timerFontSize = screenWidth < 360 ? 52.0 : 64.0;

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: timerSize,
          height: timerSize,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: screenWidth < 360 ? 6 : 8,
            backgroundColor: AppColors.onSurface.withOpacity(0.05),
            valueColor: AlwaysStoppedAnimation<Color>(
              seconds < 30
                  ? AppColors.primaryRed
                  : AppColors.primaryPink.withOpacity(0.8),
            ),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '0$minutes:$remainingSeconds',
              style: GoogleFonts.manrope(
                fontSize: timerFontSize,
                fontWeight: FontWeight.w800,
                color: AppColors.onSurface,
              ),
            ),
            Text(
              l10n.remainingTime,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface.withOpacity(0.3),
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActivePlayersSection(
    BuildContext context,
    GameState state,
    AppLocalizations l10n,
  ) {
    final eliminated = state.eliminatedPlayers.toSet();
    final hostName =
        state.connectedPlayers.isNotEmpty ? state.connectedPlayers.first : null;
    final activePlayers = state.connectedPlayers
        .where((player) => !eliminated.contains(player))
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.participants,
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface.withOpacity(0.5),
                  letterSpacing: 1,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  l10n.onlineCount(activePlayers.length),
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: Colors.greenAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: MediaQuery.of(context).size.width < 380
                  ? 1.4
                  : 1.3,
            ),
            itemCount: activePlayers.length,
            itemBuilder: (context, index) {
              final playerName = activePlayers[index];
              return _PlayerCard(
                name: playerName,
                // First player in the original roster is the host
                isHost: playerName == hostName,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPeekingToolbar(
    BuildContext context,
    GameState state,
    MultiplayerState mpState,
    AppLocalizations l10n,
  ) {
    final isSpy = state.isSpyPlayer(mpState.playerName);
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: state.isPeeking ? 60 : 0,
            margin: const EdgeInsets.symmetric(horizontal: 40),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh.withOpacity(0.9),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: state.isPeeking
                ? Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isSpy
                              ? AppColors.primaryRed
                              : Colors.greenAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        isSpy ? l10n.youAreSpy : l10n.yourSecretWord,
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSpy
                              ? AppColors.primaryRed
                              : AppColors.onSurface.withOpacity(0.4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          isSpy ? '???' : state.secretWord,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.epilogue(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: isSpy
                                ? AppColors.primaryRed
                                : AppColors.gold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) {
              if (!state.isPeeking) {
                context.read<GameCubit>().togglePeeking();
              }
            },
            onTapUp: (_) {
              if (state.isPeeking) {
                context.read<GameCubit>().togglePeeking();
              }
            },
            onTapCancel: () {
              if (state.isPeeking) {
                context.read<GameCubit>().togglePeeking();
              }
            },
            child: Container(
              height: 100,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFB00020), // Crimson start
                    Color(0xFFFF8B94), // Pink end
                  ],
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.remove_red_eye, color: Colors.white),
                    const SizedBox(width: 12),
                    Text(
                      l10n.tapToSeeWord,
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallBoxedTitle extends StatelessWidget {
  final String text;
  const _SmallBoxedTitle({required this.text});

  Widget _buildLine(String line) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: line.split('').map((char) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            char,
            style: GoogleFonts.epilogue(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: AppColors.primaryRed,
              height: 1.15,
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = text.trim().split(RegExp(r'\s+'));
    if (words.length <= 1) {
      return _buildLine(text);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildLine(words.first),
        const SizedBox(height: 2),
        _buildLine(words.sublist(1).join(' ')),
      ],
    );
  }
}

class _PlayerCard extends StatelessWidget {
  final String name;
  final bool isHost;

  const _PlayerCard({required this.name, this.isHost = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Stack(
        children: [
          if (isHost)
            const Positioned(
              top: 12,
              right: 12,
              child: Icon(Icons.stars, color: AppColors.gold, size: 16),
            ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        shape: BoxShape.circle,
                        image: const DecorationImage(
                          image: AssetImage('assets/ritualist_avatar.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.greenAccent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.surfaceContainerHigh,
                          width: 2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  name,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
