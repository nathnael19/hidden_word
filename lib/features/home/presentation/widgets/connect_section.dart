import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hidden_word/core/style/app_colors.dart';
import 'package:hidden_word/l10n/app_localizations.dart';
import 'package:hidden_word/features/home/presentation/cubit/home_cubit.dart';
import 'package:hidden_word/features/home/presentation/cubit/home_state.dart';
import 'package:hidden_word/features/game_lobby/presentation/pages/game_lobby_page.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_cubit.dart';
import 'package:hidden_word/features/multiplayer/presentation/cubit/multiplayer_state.dart';
import 'package:hidden_word/features/room_lobby/presentation/pages/room_lobby_page.dart';
import 'package:hidden_word/features/join_room/presentation/pages/join_room_page.dart';

class ConnectSection extends StatelessWidget {
  const ConnectSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state is! HomeLoaded) {
          return const Scaffold(
            backgroundColor: AppColors.obsidian,
            body: SizedBox(),
          );
        }

        final isMain = state.connectViewMode == ConnectViewMode.main;

        return PopScope(
          canPop: isMain,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            final netState = context.read<MultiplayerCubit>().state;
            if (netState.status == MultiplayerStatus.hosting ||
                netState.status == MultiplayerStatus.connected) {
              await context.read<MultiplayerCubit>().stopMultiplayer();
            }
            if (context.mounted) {
              context.read<HomeCubit>().setConnectViewMode(
                ConnectViewMode.main,
              );
            }
          },
          child: Scaffold(
            backgroundColor: AppColors.obsidian,
            appBar: isMain
                ? AppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    scrolledUnderElevation: 0,
                    iconTheme: const IconThemeData(color: AppColors.onSurface),
                    title: Text(
                      AppLocalizations.of(context)!.connectNav,
                      style: GoogleFonts.epilogue(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.onSurface,
                        letterSpacing: 1.0,
                      ),
                    ),
                  )
                : null,
            body: switch (state.connectViewMode) {
              ConnectViewMode.main => const GameLobbyPage(),
              ConnectViewMode.host => const RoomLobbyPage(),
              ConnectViewMode.join => const JoinRoomPage(),
            },
          ),
        );
      },
    );
  }
}
