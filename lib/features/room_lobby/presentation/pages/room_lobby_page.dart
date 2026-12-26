import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hidden_word/core/style/app_colors.dart';
import 'package:hidden_word/features/game/presentation/pages/secret_reveal_page.dart';
import 'package:hidden_word/features/room_lobby/presentation/cubit/room_lobby_cubit.dart';
import 'package:hidden_word/features/room_lobby/presentation/cubit/room_lobby_state.dart';
import 'package:hidden_word/features/home/presentation/cubit/home_cubit.dart';
import 'package:hidden_word/features/home/presentation/cubit/home_state.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_cubit.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_state.dart';
import 'package:hidden_word/features/game/presentation/cubit/game_cubit.dart';
import 'package:hidden_word/core/game/lobby_category_mapping.dart';
import 'package:hidden_word/features/game/data/models/word_category.dart';
import 'package:hidden_word/features/game/data/repositories/word_repository.dart';
import 'package:hidden_word/features/room_lobby/presentation/widgets/agent_roster_section.dart';
import 'package:hidden_word/features/room_lobby/presentation/widgets/mission_briefing_card.dart';
import 'package:hidden_word/features/room_lobby/presentation/widgets/room_lobby_header.dart';
import 'package:hidden_word/features/room_lobby/presentation/widgets/start_mission_button.dart';
import 'package:hidden_word/features/qr/presentation/widgets/qr_display_widget.dart';
import 'package:hidden_word/l10n/app_localizations.dart';

class RoomLobbyPage extends StatefulWidget {
  const RoomLobbyPage({super.key});

  @override
  State<RoomLobbyPage> createState() => _RoomLobbyPageState();
}

class _RoomLobbyPageState extends State<RoomLobbyPage> {
  late TextEditingController _roomNameController;
  late Future<List<WordCategory>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    context.read<RoomLobbyCubit>().init();
    _roomNameController = TextEditingController();
    _categoriesFuture = WordRepository.loadCategories();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_roomNameController.text.isEmpty) {
      _roomNameController.text = AppLocalizations.of(context)!.defaultRoomName;
    }
  }

  @override
  void dispose() {
    _roomNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoomLobbyCubit, RoomLobbyState>(
      builder: (context, roomState) {
        return BlocBuilder<MultiplayerCubit, MultiplayerState>(
          builder: (context, netState) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RoomLobbyHeader(
                      netState: netState,
                      onBackTap: () async {
                        if (netState.status == MultiplayerStatus.hosting) {
                          await context
                              .read<MultiplayerCubit>()
                              .stopMultiplayer();
                        }
                        if (context.mounted) {
                          context.read<HomeCubit>().setConnectViewMode(
                            ConnectViewMode.main,
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    if (netState.status == MultiplayerStatus.error &&
                        (netState.errorMessage?.isNotEmpty ?? false))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildHostingErrorBanner(netState.errorMessage!),
                      ),
                    MissionBriefingCard(
                      roomNameController: _roomNameController,
                      netState: netState,
                      onStartHosting: () async {
                        context.read<MultiplayerCubit>().prepareNewSession();
                        await context.read<MultiplayerCubit>().startHosting(
                          _roomNameController.text.trim(),
                        );
                      },
                      onStopHosting: () async {
                        await context
                            .read<MultiplayerCubit>()
                            .stopMultiplayer();
                      },
                    ),
                    if (netState.status == MultiplayerStatus.hosting &&
                        netState.hostIp != null &&
                        netState.hostPort != null) ...[
                      const SizedBox(height: 16),
                      QrDisplayWidget(
                        ip: netState.hostIp!,
                        port: netState.hostPort!,
                        roomName: netState.roomName ?? '',
                      ),
                    ],
                    const SizedBox(height: 20),
                    AgentRosterSection(
                      connectedPlayers: netState.connectedPlayers,
                      localPlayerName: netState.playerName,
                    ),
                    if (kDebugMode &&
                        netState.status == MultiplayerStatus.hosting) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () {
                            context.read<MultiplayerCubit>().toggleMockPlayers();
                          },
                          icon: Icon(
                            context.read<MultiplayerCubit>().hasMockPlayers
                                ? Icons.person_remove_outlined
                                : Icons.group_add_outlined,
                            size: 16,
                            color: Colors.amberAccent,
                          ),
                          label: Text(
                            context.read<MultiplayerCubit>().hasMockPlayers
                                ? 'Clear Test Players (Debug)'
                                : 'Add Test Players (Debug)',
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.amberAccent,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _buildSpyCountSelector(context, roomState, netState),
                    const SizedBox(height: 16),
                    _buildCategorySelector(context, roomState),
                    const SizedBox(height: 16),
                    _buildDiscussionTimeSelector(context, roomState),
                    const SizedBox(height: 20),
                    StartMissionButton(
                      netState: netState,
                      onStartTap: () async {
                        final lobbyState = context.read<RoomLobbyCubit>().state;
                        final categoryIds = resolveCategoryIdsFromLobby(
                          lobbyState.selectedCategories,
                        );
                        final connectedPlayers = context
                            .read<MultiplayerCubit>()
                            .state
                            .connectedPlayers;
                        final hostName = context
                            .read<MultiplayerCubit>()
                            .state
                            .playerName;
                        final totalRoster = [hostName, ...connectedPlayers];
                        if (totalRoster.length <
                            StartMissionButton.minPlayersToStart) {
                          return;
                        }

                        context.read<MultiplayerCubit>().prepareNewSession();
                        await context.read<GameCubit>().init(
                          totalRoster.length,
                          categoryId: categoryIds,
                          connectedPlayers: totalRoster,
                          spyCount: lobbyState.spyCount,
                          discussionDurationSeconds:
                              lobbyState.discussionSeconds,
                        );
                        if (context.mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SecretRevealPage(),
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSpyCountSelector(
    BuildContext context,
    RoomLobbyState roomState,
    MultiplayerState netState,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final totalPlayers = 1 + netState.connectedPlayers.length;
    final maxSpies = totalPlayers >= 3 ? totalPlayers - 1 : 10;
    final currentCount = roomState.spyCount.clamp(1, maxSpies);
    final canDecrement = currentCount > 1;
    final canIncrement = currentCount < maxSpies;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh.withOpacity(0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.visibility_off_outlined,
            color: AppColors.primaryRed,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.numberOfSpies,
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Colors.white70,
                letterSpacing: 1.4,
              ),
            ),
          ),
          _buildStepperButton(
            key: const Key('decrement_spy_count'),
            icon: Icons.remove_rounded,
            enabled: canDecrement,
            onTap: canDecrement
                ? () => context
                    .read<RoomLobbyCubit>()
                    .updateSpyCount(currentCount - 1)
                : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              l10n.spyCountLabel(currentCount),
              style: GoogleFonts.epilogue(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          _buildStepperButton(
            key: const Key('increment_spy_count'),
            icon: Icons.add_rounded,
            enabled: canIncrement,
            onTap: canIncrement
                ? () => context
                    .read<RoomLobbyCubit>()
                    .updateSpyCount(currentCount + 1)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildStepperButton({
    required Key key,
    required IconData icon,
    required bool enabled,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: enabled
              ? AppColors.primaryRed.withOpacity(0.85)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? Colors.white : Colors.white24,
        ),
      ),
    );
  }

  Widget _buildCategorySelector(
    BuildContext context,
    RoomLobbyState roomState,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final isAmharic = Localizations.localeOf(context).languageCode == 'am';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh.withOpacity(0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.category_outlined,
                color: AppColors.gold,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.wordCategories,
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Colors.white70,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<WordCategory>>(
            future: _categoriesFuture,
            builder: (context, snapshot) {
              final categories = snapshot.data ?? const [];
              if (categories.isEmpty) {
                return const SizedBox(
                  height: 36,
                  child: Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.gold,
                      ),
                    ),
                  ),
                );
              }

              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((category) {
                  final isSelected =
                      roomState.selectedCategories.contains(category.id);
                  final label = isAmharic ? category.nameAm : category.name;

                  return GestureDetector(
                    key: Key('category_chip_${category.id}'),
                    onTap: () => context
                        .read<RoomLobbyCubit>()
                        .toggleCategory(category.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.gold
                            : Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isSelected) ...[
                            const Icon(
                              Icons.check_circle,
                              size: 14,
                              color: Colors.black,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            label,
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? Colors.black : Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDiscussionTimeSelector(
    BuildContext context,
    RoomLobbyState roomState,
  ) {
    const options = [60, 90, 120, 180];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh.withOpacity(0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.timer_outlined, color: AppColors.gold, size: 18),
              const SizedBox(width: 8),
              Text(
                'DISCUSSION TIME',
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Colors.white70,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: options.map((seconds) {
              final isSelected = roomState.discussionSeconds == seconds;
              final label = seconds >= 60 && seconds % 60 == 0
                  ? '${seconds ~/ 60}m'
                  : '${seconds}s';
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: seconds == options.last ? 0 : 8,
                  ),
                  child: GestureDetector(
                    onTap: () => context
                        .read<RoomLobbyCubit>()
                        .updateDiscussionSeconds(seconds),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.gold
                            : Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        label,
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: isSelected ? Colors.black : Colors.white70,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHostingErrorBanner(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withOpacity(0.35)),
      ),
      child: Text(
        message,
        style: GoogleFonts.beVietnamPro(
          fontSize: 13,
          color: Colors.redAccent.shade100,
          height: 1.35,
        ),
      ),
    );
  }
}
