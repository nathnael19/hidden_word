import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hidden_word/core/style/app_colors.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_cubit.dart';
import 'package:hidden_word/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:hidden_word/features/settings/presentation/cubit/settings_state.dart';
import 'package:hidden_word/l10n/app_localizations.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsCubit>().state;
    _nameController = TextEditingController(text: settings.playerName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        // Sync controller if name changes from outside (e.g. randomize in settings)
        if (_nameController.text != state.playerName) {
          _nameController.text = state.playerName;
        }

        return Scaffold(
          backgroundColor: AppColors.obsidian,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            iconTheme: const IconThemeData(color: AppColors.onSurface),
            title: Text(
              l10n.settingsTitle,
              style: GoogleFonts.epilogue(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.onSurface,
              ),
            ),
          ),
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  _buildSectionTitle(l10n.agentProfile),
                  const SizedBox(height: 10),
                  _buildAgentNameCard(context, state, l10n),
                  const SizedBox(height: 20),
                  _buildSectionTitle(l10n.gameplayAccessibility),
                  const SizedBox(height: 10),
                  _buildSettingCard(
                    icon: Icons.language_rounded,
                    title: l10n.languageLabel,
                    subtitle: state.language == 'am'
                        ? l10n.amharicSubtitle
                        : l10n.englishSubtitle,
                    trailing: _buildLanguageToggle(context, state.language),
                  ),
                  const SizedBox(height: 10),
                  _buildSettingCard(
                    icon: Icons.volume_up_rounded,
                    title: l10n.soundEffects,
                    subtitle: l10n.soundEffectsSubtitle,
                    trailing: _buildSwitch(
                      value: state.isSoundEnabled,
                      onChanged: (_) =>
                          context.read<SettingsCubit>().toggleSound(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildSettingCard(
                    icon: Icons.vibration_rounded,
                    title: l10n.hapticFeedback,
                    subtitle: l10n.hapticFeedbackSubtitle,
                    trailing: _buildSwitch(
                      value: state.isHapticEnabled,
                      onChanged: (_) =>
                          context.read<SettingsCubit>().toggleHaptic(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildSettingCard(
                    icon: Icons.timer_outlined,
                    title: l10n.gameTimer,
                    subtitle: l10n.gameTimerSubtitle,
                    trailing: _buildSwitch(
                      value: state.isTimerVisible,
                      onChanged: (_) =>
                          context.read<SettingsCubit>().toggleTimer(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildSectionTitle(l10n.knowledgeBase),
                  const SizedBox(height: 10),
                  _buildLinkCard(
                    icon: Icons.history_edu_rounded,
                    title: l10n.credits,
                  ),
                  const SizedBox(height: 10),
                  _buildLinkCard(
                    icon: Icons.groups_rounded,
                    title: l10n.aboutDevelopers,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.manrope(
        fontSize: 11,
        fontWeight: FontWeight.w900,
        color: AppColors.onSurface.withValues(alpha: 0.3),
        letterSpacing: 2,
      ),
    );
  }

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.obsidian,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryRed.withValues(alpha: 0.8),
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.epilogue(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 12,
                    color: AppColors.onSurface.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _buildLinkCard({required IconData icon, required String title}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.primaryRed.withValues(alpha: 0.8),
            size: 20,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.epilogue(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: AppColors.onSurface.withValues(alpha: 0.2),
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageToggle(BuildContext context, String currentLang) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.obsidian,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.read<SettingsCubit>().setLanguage('am'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: currentLang == 'am'
                    ? AppColors.primaryRed.withValues(alpha: 0.2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                'አማርኛ',
                style: GoogleFonts.beVietnamPro(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: currentLang == 'am'
                      ? AppColors.primaryRed
                      : AppColors.onSurface.withValues(alpha: 0.3),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => context.read<SettingsCubit>().setLanguage('en'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: currentLang == 'en'
                    ? AppColors.primaryRed.withValues(alpha: 0.2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                'EN',
                style: GoogleFonts.beVietnamPro(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: currentLang == 'en'
                      ? AppColors.primaryRed
                      : AppColors.onSurface.withValues(alpha: 0.3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgentNameCard(
    BuildContext context,
    SettingsState state,
    AppLocalizations l10n,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.fingerprint_rounded,
                color: AppColors.gold.withValues(alpha: 0.8),
                size: 15,
              ),
              const SizedBox(width: 6),
              Text(
                l10n.codename,
                style: GoogleFonts.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: AppColors.gold.withValues(alpha: 0.8),
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.obsidian,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    style: GoogleFonts.epilogue(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurface,
                    ),
                    onChanged: (val) {
                      final trimmed = val.trim();
                      if (trimmed.isNotEmpty) {
                        context.read<SettingsCubit>().setPlayerName(trimmed);
                        context.read<MultiplayerCubit>().setPlayerName(trimmed);
                      }
                    },
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      hintText: l10n.identifyYourself,
                      hintStyle: GoogleFonts.epilogue(
                        fontSize: 15,
                        color: AppColors.onSurface.withValues(alpha: 0.2),
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    final names = [
                      'SHADOW',
                      'ECHO',
                      'SILENT',
                      'SPECTER',
                      'GHOST',
                      'VIPER',
                      'NOVA',
                      'RAVEN',
                      'CIPHER',
                      'ORACLE',
                    ];
                    final suffixes = [
                      'AGENT',
                      'OPERATOR',
                      'WALKER',
                      'BLADE',
                      'SOUL',
                      'MIND',
                    ];
                    final rand = DateTime.now().millisecond;
                    final name = names[rand % names.length];
                    final suffix =
                        suffixes[(rand ~/ names.length) % suffixes.length];
                    final id = (rand % 900) + 100;
                    final newName = '$name $suffix $id';

                    context.read<SettingsCubit>().setPlayerName(newName);
                    context.read<MultiplayerCubit>().setPlayerName(newName);
                    // Name change will sync via the build() check
                  },
                  icon: Icon(
                    Icons.casino_outlined,
                    color: AppColors.onSurface.withValues(alpha: 0.3),
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitch({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Switch(
      value: value,
      onChanged: onChanged,
      activeThumbColor: Colors.white,
      activeTrackColor: AppColors.primaryRed,
      inactiveTrackColor: AppColors.obsidian,
    );
  }
}
