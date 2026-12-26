// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'THE HIDDEN WORD';

  @override
  String get appTitlePart1 => 'HIDDEN';

  @override
  String get appTitlePart2 => 'WORD';

  @override
  String get appSubtitle =>
      'One of you is the spy. Choose your words carefully.';

  @override
  String get homeNav => 'HOME';

  @override
  String get connectNav => 'CONNECT';

  @override
  String get rulesNav => 'RULES';

  @override
  String get settingsNav => 'SETTINGS';

  @override
  String get timerLabel => 'TIMER';

  @override
  String get roundsLabel => 'ROUNDS';

  @override
  String get wins => 'Wins';

  @override
  String get startMission => 'START GAME';

  @override
  String get preparePokerFace => 'KEEP A STRAIGHT FACE';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get personalizeRitual => 'GAME SETTINGS';

  @override
  String get gameplayAccessibility => 'GAMEPLAY & ACCESSIBILITY';

  @override
  String get languageLabel => 'Language';

  @override
  String get englishSubtitle => 'English';

  @override
  String get amharicSubtitle => 'ባህላዊ ቋንቋ (አማርኛ)';

  @override
  String get soundEffects => 'Sound Effects';

  @override
  String get soundEffectsSubtitle => 'Game sound effects';

  @override
  String get hapticFeedback => 'Haptic Feedback';

  @override
  String get hapticFeedbackSubtitle => 'Vibrate on taps and alerts';

  @override
  String get gameTimer => 'Game Timer';

  @override
  String get gameTimerSubtitle => 'Show countdown timer';

  @override
  String get knowledgeBase => 'HELP & INFO';

  @override
  String get credits => 'Credits';

  @override
  String get aboutDevelopers => 'About the Developers';

  @override
  String get ritualContinues => 'YOUR PROGRESS';

  @override
  String get ritualContinuesSubtitle =>
      'Your stats are saved automatically. Keep playing to unlock new avatars and word packs.';

  @override
  String get abortMission => 'LEAVE GAME';

  @override
  String get agentProfile => 'YOUR PROFILE';

  @override
  String get codename => 'NICKNAME';

  @override
  String get identifyYourself => 'ENTER YOUR NAME...';

  @override
  String get connectedHostWaiting =>
      'Connected! Waiting for the host to start...';

  @override
  String get connectivityInfo =>
      'Make sure everyone is on the same Wi-Fi or mobile hotspot to find nearby games.';

  @override
  String get connectivityInfoPart1 => 'Make sure everyone is on the ';

  @override
  String get connectivityInfoPart2 => 'same Wi-Fi';

  @override
  String get connectivityInfoPart3 =>
      ' or mobile hotspot to find nearby games.';

  @override
  String get playerIdLabel => 'PLAYER ID';

  @override
  String get secretWord => 'SECRET WORD';

  @override
  String get secretWordReveal => 'YOUR SECRET WORD';

  @override
  String playerReadyStatus(int count, int total) {
    return '$count of $total players ready';
  }

  @override
  String get dontShowSecret => 'Keep your word a secret';

  @override
  String get waitingForHost => 'WAITING FOR HOST...';

  @override
  String get hostConfiguring => 'The host is setting up the game.';

  @override
  String get waitingForHostAm => 'Waiting for host...';

  @override
  String get ready => 'READY';

  @override
  String get pressToOpen => 'TAP TO REVEAL';

  @override
  String get pressToOpenSubtitle =>
      'Tap to see your word. Make sure nobody is peeking.';

  @override
  String get youAreSpy => 'YOU ARE THE SPY!';

  @override
  String get secretWordLabel => 'SECRET WORD';

  @override
  String get defaultRoomName => 'GAME ROOM';

  @override
  String get hostMission => 'Host a Game';

  @override
  String get broadcastingFrequency => 'Room is open and waiting for players...';

  @override
  String get initializeFrequency => 'Set up a room for your friends to join.';

  @override
  String get statusFailed => 'FAILED';

  @override
  String get statusBroadcasting => 'OPEN';

  @override
  String get statusStarting => 'STARTING...';

  @override
  String get statusOffline => 'OFFLINE';

  @override
  String get statusReadying => 'GETTING READY...';

  @override
  String get statusReady => 'READY';

  @override
  String get statusJoined => 'JOINED';

  @override
  String get statusEncrypting => 'SETTING UP...';

  @override
  String get missionBriefing => 'ROOM SETUP';

  @override
  String get roomIdentifier => 'ROOM NAME';

  @override
  String get hostCodename => 'YOUR NAME';

  @override
  String get updateMissionIdentity => 'UPDATE ROOM';

  @override
  String get initializeBroadcast => 'OPEN ROOM';

  @override
  String get missionParameters => 'GAME SETTINGS';

  @override
  String get numberOfSpies => 'SPIES';

  @override
  String spyCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spies',
      one: '1 Spy',
    );
    return '$_temp0';
  }

  @override
  String get wordCategories => 'WORD CATEGORIES';

  @override
  String get categoryTraditionalFood => 'Traditional Food';

  @override
  String get categoryHeritageSites => 'Heritage Sites';

  @override
  String get categoryEthiopianCulture => 'Ethiopian Culture';

  @override
  String get categorySports => 'Sports';

  @override
  String get discussionTimer => '60s Discussion Timer';

  @override
  String get discussionTimerDesc => 'Keep the round moving';

  @override
  String get secureFrequency => 'ROOM STATUS';

  @override
  String get localNetworkBroadcastActive => 'ROOM IS OPEN ON LOCAL WI-FI';

  @override
  String get agentRoster => 'Players';

  @override
  String get youHost => 'You (Host)';

  @override
  String get badgeHost => 'HOST';

  @override
  String get beginMission => 'START GAME';

  @override
  String get briefingRequirement => 'WAITING FOR EVERYONE TO BE READY';

  @override
  String minPlayersRequirement(int count) {
    return 'NEED AT LEAST 3 PLAYERS TO START ($count/3)';
  }

  @override
  String get discussionPhase => 'DISCUSSION';

  @override
  String get whoIsTheSpy => 'Who is the Spy?';

  @override
  String get liveSession => 'LIVE';

  @override
  String get remainingTime => 'TIME LEFT';

  @override
  String get participants => 'PLAYERS';

  @override
  String onlineCount(int count) {
    return '$count Online';
  }

  @override
  String get yourSecretWord => 'Your secret word:';

  @override
  String get tapToSeeWord => 'TAP TO SEE WORD';

  @override
  String get waitingForOthers => 'Waiting for everyone else...';

  @override
  String get secretContinues => 'Keep it a secret...';

  @override
  String get trustNoOne => 'Watch closely—anyone could be the spy.';

  @override
  String get votingStatus => 'VOTES';

  @override
  String get playersVoting => 'Players are voting';

  @override
  String get decisionInProgress => 'Voting in progress';

  @override
  String get votedSelected => 'Selected';

  @override
  String get votedSelect => 'Select';

  @override
  String get missionComplete => 'GAME OVER';

  @override
  String get truthRevealed => 'ROUND RESULTS';

  @override
  String get spyLabel => 'THE SPY!';

  @override
  String get unknown => 'Unknown';

  @override
  String spyCaughtDesc(String names) {
    return 'Spy caught! The group voted out $names.';
  }

  @override
  String spyEscapedDesc(String name) {
    return 'The spy got away! The group voted out $name by mistake.';
  }

  @override
  String get citizensWin => 'PLAYERS WIN!';

  @override
  String get spyWins => 'SPY WINS!';

  @override
  String get justicePrevailed => 'You caught the spy!';

  @override
  String get missionFailed => 'The spy fooled you!';

  @override
  String get playAgain => 'PLAY AGAIN';

  @override
  String get mainMenu => 'MAIN MENU';

  @override
  String get nearbyGames => 'Nearby Games';

  @override
  String get autoScanning => 'Auto-scanning';

  @override
  String get interceptingSignals => 'SEARCHING FOR GAMES...';

  @override
  String get noRoomsLocated => 'NO GAMES FOUND';

  @override
  String get ensureHostVisible =>
      'Make sure the host is on the same\nWi-Fi or hotspot.';

  @override
  String get readyToDeploy => 'CONNECTED • READY TO PLAY';

  @override
  String get scanToJoin => 'SCAN TO JOIN';

  @override
  String get scanQrCode => 'Scan QR Code';

  @override
  String get scanQrSubtitle => 'Point your camera at the host\'s QR code';

  @override
  String get qrInvalidFormat =>
      'Invalid QR code — scan a Hidden Word room code';

  @override
  String get qrConnecting => 'Connecting to room...';

  @override
  String get orLabel => 'OR';

  @override
  String get roundResultTitle => 'ROUND RESULT';

  @override
  String get playerEjected => 'EJECTED';

  @override
  String ejectedWasSpy(String name) {
    return '$name was a SPY!';
  }

  @override
  String ejectedWasInnocent(String name) {
    return '$name was innocent.';
  }

  @override
  String get noOneEjected => 'The vote was tied — no one was ejected.';

  @override
  String spiesRemaining(int count) {
    return '$count spies still remain among you.';
  }

  @override
  String get continueToDiscussion => 'CONTINUE';

  @override
  String get seeFinalResult => 'SEE FINAL RESULT';

  @override
  String get waitingForHostRound => 'Waiting for the host to continue...';

  @override
  String get youWereEjected =>
      'You were voted out. Hang tight and watch the rest of the round.';

  @override
  String get connectToPlay => 'CONNECT TO PLAY';

  @override
  String get connectToPlaySubtitle =>
      'Host a game or join one from the Connect tab to play.';
}
