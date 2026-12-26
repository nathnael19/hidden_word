import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hidden_word/core/style/app_colors.dart';
import 'package:hidden_word/features/home/presentation/cubit/home_cubit.dart';
import 'package:hidden_word/features/home/presentation/cubit/home_state.dart';
import 'package:hidden_word/features/home/presentation/widgets/game_card.dart';
import 'package:hidden_word/features/home/presentation/widgets/launcher_hero_section.dart';
import 'package:hidden_word/features/home/presentation/widgets/connect_section.dart';
import 'package:hidden_word/features/settings/presentation/pages/settings_page.dart';
import 'package:hidden_word/l10n/app_localizations.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().init();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state is HomeLoading) {
          return const Scaffold(
            backgroundColor: AppColors.obsidian,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primaryPink),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.obsidian,
          extendBodyBehindAppBar: true,
          appBar: _buildAppBar(context, l10n),
          body: _buildVaultTab(),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.appTitlePart1,
            style: GoogleFonts.epilogue(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.onSurface,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            l10n.appTitlePart2,
            style: GoogleFonts.epilogue(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.primaryPink,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.sensors_rounded),
          color: AppColors.onSurface,
          tooltip: l10n.connectNav,
          onPressed: () => _openConnect(context),
        ),
        IconButton(
          icon: const Icon(Icons.settings_rounded),
          color: AppColors.onSurface,
          tooltip: l10n.settingsNav,
          onPressed: () => _openSettings(context),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  void _openConnect(BuildContext context) {
    context.read<HomeCubit>().setConnectViewMode(ConnectViewMode.main);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ConnectSection()),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsPage()),
    );
  }

  Widget _buildVaultTab() {
    return Stack(
      children: [
        _buildBackgroundGlows(),
        SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(
                child: LauncherHeroSection(),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    GameCard(
                      title: 'HIDDEN WORD',
                      subtitle: 'FIND THE SPY',
                      description: 'Guess who the spy is while keeping the secret word safe.',
                      accentColor: AppColors.primaryPink,
                      onTap: () {
                        // flow.md §2: a game can only start from a real session,
                        // so route the player to Connect to host or join.
                        _openConnect(context);
                      },
                    ),
                    const SizedBox(height: 12),
                    const GameCard(
                      title: 'SPYFALL',
                      subtitle: 'COMING SOON',
                      description: 'A classic social deduction game set in different locations.',
                      accentColor: AppColors.gold,
                      isLocked: true,
                    ),
                    const SizedBox(height: 12),
                    const GameCard(
                      title: 'UNDERCOVER',
                      subtitle: 'COMING SOON',
                      description: 'Blend in, answer carefully, and don\'t blow your cover.',
                      accentColor: AppColors.primaryRed,
                      isLocked: true,
                    ),
                  ]),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBackgroundGlows() {
    return Stack(
      children: [
        Positioned(
          top: -100,
          right: -100,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primaryPink.withOpacity(0.1),
                  AppColors.primaryPink.withOpacity(0.01),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -50,
          left: -50,
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.gold.withOpacity(0.05),
                  AppColors.gold.withOpacity(0.01),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
