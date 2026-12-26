# Hidden Word (ስውር ቃል) — App Overview

Hidden Word is an offline-first, local-multiplayer social deduction game built with Flutter. Players connect over a local Wi-Fi network or mobile hotspot without needing an internet connection.

---

## 1. Tech Stack & Architecture

- **Framework:** Flutter (Dart SDK `^3.11.4`)
- **State Management:** `flutter_bloc` (Cubits) + `equatable`
- **Dependency Injection:** `get_it` (`lib/injection_container.dart`)
- **Local Persistence:** `shared_preferences` (player name and language preference)
- **Localization:** English (`en`) and Amharic (`am`) via `flutter_localizations` and `lib/l10n/*.arb`
- **Networking:**
  - `shelf` + `shelf_web_socket` + `web_socket_channel` for local WebSocket communication (default port `40400`)
  - `bonsoir` for mDNS service discovery (`_hiddenword._tcp`)
  - `network_info_plus` for resolving the host's local/hotspot IP
  - `qr_flutter` + `mobile_scanner` for direct QR-code room joining (`hiddenword://join?ip=...&port=...&room=...`)

### Project Entry & DI
- `lib/main.dart` initializes dependencies via `di.init()`, wraps the app in `MultiBlocProvider` (providing `HomeCubit`, `GameLobbyCubit`, `RoomLobbyCubit`, `JoinRoomCubit`, `GameCubit`, `MultiplayerCubit`, and `SettingsCubit`), applies `AppTheme.darkTheme`, and launches `SplashPage`.
- `lib/injection_container.dart` registers `GameCubit`, `SettingsCubit`, `MultiplayerCubit`, `MultiplayerService`, and `SharedPreferences` as lazy singletons, and screen-level cubits (`HomeCubit`, `GameLobbyCubit`, `RoomLobbyCubit`, `JoinRoomCubit`) as factories.

---

## 2. Design System

Defined in `DESIGN.md` ("Cinematic Heritage" / "The Modern Meskel Square"):
- **Colors:** Obsidian background (`#1A1A1A`), primary red/pink (`#E63946`), secondary gold (`#FFD700`), and forest green (`#006400`).
- **Typography:** `Epilogue` for display/headlines, `Be Vietnam Pro` for titles/body (chosen to balance Latin and Amharic script), and `Manrope` for labels/timers.
- **Visual Style:** Tonal layering over 1px borders, subtle gradients on primary actions, and glassmorphic overlays.

---

## 3. Navigation & Connection Flow

`HomePage` (`lib/features/home/presentation/pages/home_page.dart`) uses an `IndexedStack` with four bottom tabs:
1. **Vault:** Displays game cards. *Hidden Word* is active and routes the user to the Connect tab (`flow.md` requires an active multiplayer session before playing). *Spyfall* and *Undercover* are marked as "Coming Soon".
2. **Connect:** `ConnectSection` lets the player choose to **Host** (`RoomLobbyPage`) or **Join** (`JoinRoomPage`).
3. **Rules:** Placeholder screen ("Coming Soon").
4. **Settings:** Configure player name and switch language (`en` / `am`).

### Hosting (`RoomLobbyPage`)
1. The host enters a room name and starts hosting.
2. `MultiplayerCubit.startHosting()` starts the WebSocket server on `0.0.0.0:40400` (falling back to an OS-assigned port if busy) and broadcasts the room via mDNS.
3. The UI displays a QR code (`QrDisplayWidget`) with the host IP, port, and room name, along with the live player roster.
4. The host selects one or more word categories (loaded from `assets/words.json` via `WordRepository`) and the number of spies, then starts the game.

### Joining (`JoinRoomPage`)
1. Clients can either scan the host's QR code (`QrScannerPage` → `MultiplayerCubit.connectByQr()`) or pick a nearby room discovered via mDNS (`NearbyGamesList` → `MultiplayerCubit.connectToHost()`).
2. Upon connecting, the client sends a `JOIN` action with its `playerName`.
3. `JoinRoomPage` listens for `GameState.sessionActive` transitioning from `false` to `true`, then navigates to `SecretRevealPage`.

---

## 4. Game Loop & Host Authority

The host is authoritative for all game state (`GameCubit` + `MultiplayerCubit`). Clients receive `phaseSync` updates over WebSocket and send `READY` and `VOTE` actions back to the host.

### Protocol-Level Secrecy
Before broadcasting `GameState` to each client, `MultiplayerCubit.redactStateForClient()` strips sensitive data:
- Spies receive an empty `secretWord` (`''`).
- Players only see their own spy status (never the identities of other spies).
- Full information is only sent when `phase == GamePhase.results`.

### Game Phases (`GamePhase`)
1. **Reveal (`reveal`):**
   - Each player sees either the secret word (citizens) or that they are a spy.
   - Players tap Ready. Once all active connected players are ready, the host transitions to `discussion`.
2. **Discussion (`discussion`):**
   - Host runs a 105-second countdown timer and broadcasts ticks to clients.
   - When the timer reaches `0`, the host automatically starts `voting`.
3. **Voting (`voting`):**
   - Host runs a 45-second countdown timer.
   - Active players vote for who they think the spy is.
   - Once all active players have voted (or the timer hits `0`), the host tallies votes with `MultiplayerCubit.computeMajorityVote()`. Ties result in no ejection.
4. **Round Result (`roundResult`):**
   - Shows who was ejected (if anyone) and whether they were a spy.
   - `GameCubit.evaluateOutcome()` checks the win condition:
     - **0 spies remaining:** Citizens win.
     - **Remaining spies >= remaining citizens:** Spies win.
     - **Otherwise:** Another `discussion` → `voting` round begins with the surviving players.
5. **Results (`results`):**
   - Displays the final winner, the secret word, and all spy identities.
