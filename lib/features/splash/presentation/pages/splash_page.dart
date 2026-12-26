import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hidden_word/core/style/app_colors.dart';
import 'package:hidden_word/features/home/presentation/pages/home_page.dart';
import 'package:hidden_word/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:hidden_word/features/settings/presentation/cubit/settings_cubit.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  double _progress = 0.0;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _startLoading();
  }

  void _startLoading() {
    const duration = Duration(seconds: 4);
    const interval = Duration(milliseconds: 50);
    int elapsed = 0;

    _timer = Timer.periodic(interval, (timer) {
      elapsed += interval.inMilliseconds;
      setState(() {
        _progress = elapsed / duration.inMilliseconds;
      });

      if (elapsed >= duration.inMilliseconds) {
        timer.cancel();
        _navigateToHome();
      }
    });
  }

  void _navigateToHome() {
    final isFirstRun = context.read<SettingsCubit>().state.isFirstRun;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => isFirstRun ? const OnboardingPage() : const HomePage(),
      ),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
          Image.asset('assets/splash_bg.png', fit: BoxFit.cover),

          // Dark Gradient Overlay for cinematic feel
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.4),
                  AppColors.obsidian.withOpacity(0.8),
                  AppColors.obsidian,
                ],
              ),
            ),
          ),

          // Main Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 3),

                // ??? Logo Boxes
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildQuestionBox('ስ'),
                      _buildQuestionBox('ው'),
                      _buildQuestionBox('ር'),
                      const SizedBox(width: 10),
                      _buildQuestionBox('ቃ'),
                      _buildQuestionBox('ል'),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // SEWUR KAL
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'SEWUR KAL',
                    maxLines: 1,
                    softWrap: false,
                    style: GoogleFonts.epilogue(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: AppColors.gold,
                      letterSpacing: 5,
                    ),
                  ),
                ),

                // Red Accent Line
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  width: 48,
                  height: 3,
                  decoration: BoxDecoration(
                    color: AppColors.primaryRed,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                const SizedBox(height: 28),

                // Tagline
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Find the spy. Guard the word.',
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 13,
                      color: AppColors.onSurface.withOpacity(0.7),
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),

                const Spacer(flex: 2),

                // Initialising Ritual Progress
                _buildLoadingSection(),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionBox(String text) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      width: 36,
      height: 44,
      alignment: Alignment.center,
      child: Text(
        text,
        style: GoogleFonts.epilogue(
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: AppColors.onSurface,
        ),
      ),
    );
  }

  Widget _buildLoadingSection() {
    return Column(
      children: [
        // Progress Bar
        Container(
          width: double.infinity,
          height: 2,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(1),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: _progress,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryRed, AppColors.gold],
                ),
                borderRadius: BorderRadius.circular(1),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gold.withOpacity(0.5),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Initialising Ritual Text
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'LOADING',
                maxLines: 1,
                softWrap: false,
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface.withOpacity(0.8),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(width: 8),
              _buildAnimatedDots(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedDots() {
    return Row(
      children: List.generate(3, (index) {
        return Opacity(
          opacity: (_progress * 20 % 3).floor() == index ? 1.0 : 0.3,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 1),
            width: 4,
            height: 4,
            decoration: const BoxDecoration(
              color: AppColors.onSurface,
              shape: BoxShape.circle,
            ),
          ),
        );
      }),
    );
  }
}
