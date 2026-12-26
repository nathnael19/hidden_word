import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'THE HIDDEN WORD'**
  String get appTitle;

  /// No description provided for @appTitlePart1.
  ///
  /// In en, this message translates to:
  /// **'HIDDEN'**
  String get appTitlePart1;

  /// No description provided for @appTitlePart2.
  ///
  /// In en, this message translates to:
  /// **'WORD'**
  String get appTitlePart2;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'One of you is the spy. Choose your words carefully.'**
  String get appSubtitle;

  /// No description provided for @homeNav.
  ///
  /// In en, this message translates to:
  /// **'HOME'**
  String get homeNav;

  /// No description provided for @connectNav.
  ///
  /// In en, this message translates to:
  /// **'CONNECT'**
  String get connectNav;

  /// No description provided for @rulesNav.
  ///
  /// In en, this message translates to:
  /// **'RULES'**
  String get rulesNav;

  /// No description provided for @settingsNav.
  ///
  /// In en, this message translates to:
  /// **'SETTINGS'**
  String get settingsNav;

  /// No description provided for @timerLabel.
  ///
  /// In en, this message translates to:
  /// **'TIMER'**
  String get timerLabel;

  /// No description provided for @roundsLabel.
  ///
  /// In en, this message translates to:
  /// **'ROUNDS'**
  String get roundsLabel;

  /// No description provided for @wins.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get wins;

  /// No description provided for @startMission.
  ///
  /// In en, this message translates to:
  /// **'START GAME'**
  String get startMission;

  /// No description provided for @preparePokerFace.
  ///
  /// In en, this message translates to:
  /// **'KEEP A STRAIGHT FACE'**
  String get preparePokerFace;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @personalizeRitual.
  ///
  /// In en, this message translates to:
  /// **'GAME SETTINGS'**
  String get personalizeRitual;

  /// No description provided for @gameplayAccessibility.
  ///
  /// In en, this message translates to:
  /// **'GAMEPLAY & ACCESSIBILITY'**
  String get gameplayAccessibility;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @englishSubtitle.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishSubtitle;

  /// No description provided for @amharicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'ባህላዊ ቋንቋ (አማርኛ)'**
  String get amharicSubtitle;

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound Effects'**
  String get soundEffects;

  /// No description provided for @soundEffectsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Game sound effects'**
  String get soundEffectsSubtitle;

  /// No description provided for @hapticFeedback.
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback'**
  String get hapticFeedback;

  /// No description provided for @hapticFeedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Vibrate on taps and alerts'**
  String get hapticFeedbackSubtitle;

  /// No description provided for @gameTimer.
  ///
  /// In en, this message translates to:
  /// **'Game Timer'**
  String get gameTimer;

  /// No description provided for @gameTimerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show countdown timer'**
  String get gameTimerSubtitle;

  /// No description provided for @knowledgeBase.
  ///
  /// In en, this message translates to:
  /// **'HELP & INFO'**
  String get knowledgeBase;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get credits;

  /// No description provided for @aboutDevelopers.
  ///
  /// In en, this message translates to:
  /// **'About the Developers'**
  String get aboutDevelopers;

  /// No description provided for @ritualContinues.
  ///
  /// In en, this message translates to:
  /// **'YOUR PROGRESS'**
  String get ritualContinues;

  /// No description provided for @ritualContinuesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your stats are saved automatically. Keep playing to unlock new avatars and word packs.'**
  String get ritualContinuesSubtitle;

  /// No description provided for @abortMission.
  ///
  /// In en, this message translates to:
  /// **'LEAVE GAME'**
  String get abortMission;

  /// No description provided for @agentProfile.
  ///
  /// In en, this message translates to:
  /// **'YOUR PROFILE'**
  String get agentProfile;

  /// No description provided for @codename.
  ///
  /// In en, this message translates to:
  /// **'NICKNAME'**
  String get codename;

  /// No description provided for @identifyYourself.
  ///
  /// In en, this message translates to:
  /// **'ENTER YOUR NAME...'**
  String get identifyYourself;

  /// No description provided for @connectedHostWaiting.
  ///
  /// In en, this message translates to:
  /// **'Connected! Waiting for the host to start...'**
  String get connectedHostWaiting;

  /// No description provided for @connectivityInfo.
  ///
  /// In en, this message translates to:
  /// **'Make sure everyone is on the same Wi-Fi or mobile hotspot to find nearby games.'**
  String get connectivityInfo;

  /// No description provided for @connectivityInfoPart1.
  ///
  /// In en, this message translates to:
  /// **'Make sure everyone is on the '**
  String get connectivityInfoPart1;

  /// No description provided for @connectivityInfoPart2.
  ///
  /// In en, this message translates to:
  /// **'same Wi-Fi'**
  String get connectivityInfoPart2;

  /// No description provided for @connectivityInfoPart3.
  ///
  /// In en, this message translates to:
  /// **' or mobile hotspot to find nearby games.'**
  String get connectivityInfoPart3;

  /// No description provided for @playerIdLabel.
  ///
  /// In en, this message translates to:
  /// **'PLAYER ID'**
  String get playerIdLabel;

  /// No description provided for @secretWord.
  ///
  /// In en, this message translates to:
  /// **'SECRET WORD'**
  String get secretWord;

  /// No description provided for @secretWordReveal.
  ///
  /// In en, this message translates to:
  /// **'YOUR SECRET WORD'**
  String get secretWordReveal;

  /// No description provided for @playerReadyStatus.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} players ready'**
  String playerReadyStatus(int count, int total);

  /// No description provided for @dontShowSecret.
  ///
  /// In en, this message translates to:
  /// **'Keep your word a secret'**
  String get dontShowSecret;

  /// No description provided for @waitingForHost.
  ///
  /// In en, this message translates to:
  /// **'WAITING FOR HOST...'**
  String get waitingForHost;

  /// No description provided for @hostConfiguring.
  ///
  /// In en, this message translates to:
  /// **'The host is setting up the game.'**
  String get hostConfiguring;

  /// No description provided for @waitingForHostAm.
  ///
  /// In en, this message translates to:
  /// **'Waiting for host...'**
  String get waitingForHostAm;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'READY'**
  String get ready;

  /// No description provided for @pressToOpen.
  ///
  /// In en, this message translates to:
  /// **'TAP TO REVEAL'**
  String get pressToOpen;

  /// No description provided for @pressToOpenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap to see your word. Make sure nobody is peeking.'**
  String get pressToOpenSubtitle;

  /// No description provided for @youAreSpy.
  ///
  /// In en, this message translates to:
  /// **'YOU ARE THE SPY!'**
  String get youAreSpy;

  /// No description provided for @secretWordLabel.
  ///
  /// In en, this message translates to:
  /// **'SECRET WORD'**
  String get secretWordLabel;

  /// No description provided for @defaultRoomName.
  ///
  /// In en, this message translates to:
  /// **'GAME ROOM'**
  String get defaultRoomName;

  /// No description provided for @hostMission.
  ///
  /// In en, this message translates to:
  /// **'Host a Game'**
  String get hostMission;

  /// No description provided for @broadcastingFrequency.
  ///
  /// In en, this message translates to:
  /// **'Room is open and waiting for players...'**
  String get broadcastingFrequency;

  /// No description provided for @initializeFrequency.
  ///
  /// In en, this message translates to:
  /// **'Set up a room for your friends to join.'**
  String get initializeFrequency;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'FAILED'**
  String get statusFailed;

  /// No description provided for @statusBroadcasting.
  ///
  /// In en, this message translates to:
  /// **'OPEN'**
  String get statusBroadcasting;

  /// No description provided for @statusStarting.
  ///
  /// In en, this message translates to:
  /// **'STARTING...'**
  String get statusStarting;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'OFFLINE'**
  String get statusOffline;

  /// No description provided for @statusReadying.
  ///
  /// In en, this message translates to:
  /// **'GETTING READY...'**
  String get statusReadying;

  /// No description provided for @statusReady.
  ///
  /// In en, this message translates to:
  /// **'READY'**
  String get statusReady;

  /// No description provided for @statusJoined.
  ///
  /// In en, this message translates to:
  /// **'JOINED'**
  String get statusJoined;

  /// No description provided for @statusEncrypting.
  ///
  /// In en, this message translates to:
  /// **'SETTING UP...'**
  String get statusEncrypting;

  /// No description provided for @missionBriefing.
  ///
  /// In en, this message translates to:
  /// **'ROOM SETUP'**
  String get missionBriefing;

  /// No description provided for @roomIdentifier.
  ///
  /// In en, this message translates to:
  /// **'ROOM NAME'**
  String get roomIdentifier;

  /// No description provided for @hostCodename.
  ///
  /// In en, this message translates to:
  /// **'YOUR NAME'**
  String get hostCodename;

  /// No description provided for @updateMissionIdentity.
  ///
  /// In en, this message translates to:
  /// **'UPDATE ROOM'**
  String get updateMissionIdentity;

  /// No description provided for @initializeBroadcast.
  ///
  /// In en, this message translates to:
  /// **'OPEN ROOM'**
  String get initializeBroadcast;

  /// No description provided for @missionParameters.
  ///
  /// In en, this message translates to:
  /// **'GAME SETTINGS'**
  String get missionParameters;

  /// No description provided for @numberOfSpies.
  ///
  /// In en, this message translates to:
  /// **'SPIES'**
  String get numberOfSpies;

  /// No description provided for @spyCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Spy} other{{count} Spies}}'**
  String spyCountLabel(int count);

  /// No description provided for @wordCategories.
  ///
  /// In en, this message translates to:
  /// **'WORD CATEGORIES'**
  String get wordCategories;

  /// No description provided for @categoryTraditionalFood.
  ///
  /// In en, this message translates to:
  /// **'Traditional Food'**
  String get categoryTraditionalFood;

  /// No description provided for @categoryHeritageSites.
  ///
  /// In en, this message translates to:
  /// **'Heritage Sites'**
  String get categoryHeritageSites;

  /// No description provided for @categoryEthiopianCulture.
  ///
  /// In en, this message translates to:
  /// **'Ethiopian Culture'**
  String get categoryEthiopianCulture;

  /// No description provided for @categorySports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get categorySports;

  /// No description provided for @discussionTimer.
  ///
  /// In en, this message translates to:
  /// **'60s Discussion Timer'**
  String get discussionTimer;

  /// No description provided for @discussionTimerDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep the round moving'**
  String get discussionTimerDesc;

  /// No description provided for @secureFrequency.
  ///
  /// In en, this message translates to:
  /// **'ROOM STATUS'**
  String get secureFrequency;

  /// No description provided for @localNetworkBroadcastActive.
  ///
  /// In en, this message translates to:
  /// **'ROOM IS OPEN ON LOCAL WI-FI'**
  String get localNetworkBroadcastActive;

  /// No description provided for @agentRoster.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get agentRoster;

  /// No description provided for @youHost.
  ///
  /// In en, this message translates to:
  /// **'You (Host)'**
  String get youHost;

  /// No description provided for @badgeHost.
  ///
  /// In en, this message translates to:
  /// **'HOST'**
  String get badgeHost;

  /// No description provided for @beginMission.
  ///
  /// In en, this message translates to:
  /// **'START GAME'**
  String get beginMission;

  /// No description provided for @briefingRequirement.
  ///
  /// In en, this message translates to:
  /// **'WAITING FOR EVERYONE TO BE READY'**
  String get briefingRequirement;

  /// No description provided for @minPlayersRequirement.
  ///
  /// In en, this message translates to:
  /// **'NEED AT LEAST 3 PLAYERS TO START ({count}/3)'**
  String minPlayersRequirement(int count);

  /// No description provided for @discussionPhase.
  ///
  /// In en, this message translates to:
  /// **'DISCUSSION'**
  String get discussionPhase;

  /// No description provided for @whoIsTheSpy.
  ///
  /// In en, this message translates to:
  /// **'Who is the Spy?'**
  String get whoIsTheSpy;

  /// No description provided for @liveSession.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get liveSession;

  /// No description provided for @remainingTime.
  ///
  /// In en, this message translates to:
  /// **'TIME LEFT'**
  String get remainingTime;

  /// No description provided for @participants.
  ///
  /// In en, this message translates to:
  /// **'PLAYERS'**
  String get participants;

  /// No description provided for @onlineCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Online'**
  String onlineCount(int count);

  /// No description provided for @yourSecretWord.
  ///
  /// In en, this message translates to:
  /// **'Your secret word:'**
  String get yourSecretWord;

  /// No description provided for @tapToSeeWord.
  ///
  /// In en, this message translates to:
  /// **'TAP TO SEE WORD'**
  String get tapToSeeWord;

  /// No description provided for @waitingForOthers.
  ///
  /// In en, this message translates to:
  /// **'Waiting for everyone else...'**
  String get waitingForOthers;

  /// No description provided for @secretContinues.
  ///
  /// In en, this message translates to:
  /// **'Keep it a secret...'**
  String get secretContinues;

  /// No description provided for @trustNoOne.
  ///
  /// In en, this message translates to:
  /// **'Watch closely—anyone could be the spy.'**
  String get trustNoOne;

  /// No description provided for @votingStatus.
  ///
  /// In en, this message translates to:
  /// **'VOTES'**
  String get votingStatus;

  /// No description provided for @playersVoting.
  ///
  /// In en, this message translates to:
  /// **'Players are voting'**
  String get playersVoting;

  /// No description provided for @decisionInProgress.
  ///
  /// In en, this message translates to:
  /// **'Voting in progress'**
  String get decisionInProgress;

  /// No description provided for @votedSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get votedSelected;

  /// No description provided for @votedSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get votedSelect;

  /// No description provided for @missionComplete.
  ///
  /// In en, this message translates to:
  /// **'GAME OVER'**
  String get missionComplete;

  /// No description provided for @truthRevealed.
  ///
  /// In en, this message translates to:
  /// **'ROUND RESULTS'**
  String get truthRevealed;

  /// No description provided for @spyLabel.
  ///
  /// In en, this message translates to:
  /// **'THE SPY!'**
  String get spyLabel;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @spyCaughtDesc.
  ///
  /// In en, this message translates to:
  /// **'Spy caught! The group voted out {names}.'**
  String spyCaughtDesc(String names);

  /// No description provided for @spyEscapedDesc.
  ///
  /// In en, this message translates to:
  /// **'The spy got away! The group voted out {name} by mistake.'**
  String spyEscapedDesc(String name);

  /// No description provided for @citizensWin.
  ///
  /// In en, this message translates to:
  /// **'PLAYERS WIN!'**
  String get citizensWin;

  /// No description provided for @spyWins.
  ///
  /// In en, this message translates to:
  /// **'SPY WINS!'**
  String get spyWins;

  /// No description provided for @justicePrevailed.
  ///
  /// In en, this message translates to:
  /// **'You caught the spy!'**
  String get justicePrevailed;

  /// No description provided for @missionFailed.
  ///
  /// In en, this message translates to:
  /// **'The spy fooled you!'**
  String get missionFailed;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'PLAY AGAIN'**
  String get playAgain;

  /// No description provided for @mainMenu.
  ///
  /// In en, this message translates to:
  /// **'MAIN MENU'**
  String get mainMenu;

  /// No description provided for @nearbyGames.
  ///
  /// In en, this message translates to:
  /// **'Nearby Games'**
  String get nearbyGames;

  /// No description provided for @autoScanning.
  ///
  /// In en, this message translates to:
  /// **'Auto-scanning'**
  String get autoScanning;

  /// No description provided for @interceptingSignals.
  ///
  /// In en, this message translates to:
  /// **'SEARCHING FOR GAMES...'**
  String get interceptingSignals;

  /// No description provided for @noRoomsLocated.
  ///
  /// In en, this message translates to:
  /// **'NO GAMES FOUND'**
  String get noRoomsLocated;

  /// No description provided for @ensureHostVisible.
  ///
  /// In en, this message translates to:
  /// **'Make sure the host is on the same\nWi-Fi or hotspot.'**
  String get ensureHostVisible;

  /// No description provided for @readyToDeploy.
  ///
  /// In en, this message translates to:
  /// **'CONNECTED • READY TO PLAY'**
  String get readyToDeploy;

  /// No description provided for @scanToJoin.
  ///
  /// In en, this message translates to:
  /// **'SCAN TO JOIN'**
  String get scanToJoin;

  /// No description provided for @scanQrCode.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get scanQrCode;

  /// No description provided for @scanQrSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at the host\'s QR code'**
  String get scanQrSubtitle;

  /// No description provided for @qrInvalidFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid QR code — scan a Hidden Word room code'**
  String get qrInvalidFormat;

  /// No description provided for @qrConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to room...'**
  String get qrConnecting;

  /// No description provided for @orLabel.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get orLabel;

  /// No description provided for @roundResultTitle.
  ///
  /// In en, this message translates to:
  /// **'ROUND RESULT'**
  String get roundResultTitle;

  /// No description provided for @playerEjected.
  ///
  /// In en, this message translates to:
  /// **'EJECTED'**
  String get playerEjected;

  /// No description provided for @ejectedWasSpy.
  ///
  /// In en, this message translates to:
  /// **'{name} was a SPY!'**
  String ejectedWasSpy(String name);

  /// No description provided for @ejectedWasInnocent.
  ///
  /// In en, this message translates to:
  /// **'{name} was innocent.'**
  String ejectedWasInnocent(String name);

  /// No description provided for @noOneEjected.
  ///
  /// In en, this message translates to:
  /// **'The vote was tied — no one was ejected.'**
  String get noOneEjected;

  /// No description provided for @spiesRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} spies still remain among you.'**
  String spiesRemaining(int count);

  /// No description provided for @continueToDiscussion.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE'**
  String get continueToDiscussion;

  /// No description provided for @seeFinalResult.
  ///
  /// In en, this message translates to:
  /// **'SEE FINAL RESULT'**
  String get seeFinalResult;

  /// No description provided for @waitingForHostRound.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the host to continue...'**
  String get waitingForHostRound;

  /// No description provided for @youWereEjected.
  ///
  /// In en, this message translates to:
  /// **'You were voted out. Hang tight and watch the rest of the round.'**
  String get youWereEjected;

  /// No description provided for @connectToPlay.
  ///
  /// In en, this message translates to:
  /// **'CONNECT TO PLAY'**
  String get connectToPlay;

  /// No description provided for @connectToPlaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Host a game or join one from the Connect tab to play.'**
  String get connectToPlaySubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
