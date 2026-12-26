import 'package:equatable/equatable.dart';

enum GamePhase { reveal, discussion, voting, roundResult, results }

/// Result of evaluating the win condition after a round's ejection.
enum GameOutcome { spiesCaught, spiesWin, continueGame }

class GameState extends Equatable {
  final int currentPlayerIndex;
  final bool isRevealed;
  final int totalPlayers;
  final String secretWord;
  final bool isReady;
  final GamePhase phase;
  final int timerSeconds;
  final bool isPeeking;
  final int? votedPlayerIndex;
  final bool isVotingReady;
  final bool spyCaught;
  /// All players who are spies for this round.
  final List<String> spyPlayerNames;
  final List<String> connectedPlayers;
  final String? majorityVotedName;
  /// True after [GameCubit.init] has run for an active round (host or synced client).
  final bool sessionActive;
  /// Word category ids used for this session (words.json).
  final List<String> categoryIds;
  /// Number of spies configured for this session.
  final int spyCount;
  /// Host-configured discussion duration in seconds.
  final int discussionDurationSeconds;
  /// How many players have pressed ready (host-authoritative, synced).
  final int playersReadyCount;
  /// Players voted out across the rounds played so far.
  final List<String> eliminatedPlayers;
  /// The player ejected in the most recent round, or null if no one was.
  final String? lastEliminatedName;
  /// Whether the most recently ejected player was a spy (public reveal).
  final bool lastEliminatedWasSpy;
  /// True once a terminal win/loss has been decided.
  final bool gameOver;
  /// When [gameOver], true if the citizens won (all spies caught).
  final bool citizensWin;

  /// True when [playerName] is assigned as a spy for this round.
  bool isSpyPlayer(String playerName) =>
      playerName.isNotEmpty && spyPlayerNames.contains(playerName);

  const GameState({
    this.currentPlayerIndex = 1,
    this.isRevealed = false,
    this.totalPlayers = 0,
    this.secretWord = '',
    this.isReady = false,
    this.phase = GamePhase.reveal,
    this.timerSeconds = 0,
    this.isPeeking = false,
    this.votedPlayerIndex,
    this.isVotingReady = false,
    this.spyCaught = false,
    this.spyPlayerNames = const [],
    this.connectedPlayers = const [],
    this.majorityVotedName,
    this.sessionActive = false,
    this.categoryIds = const ['food'],
    this.spyCount = 1,
    this.discussionDurationSeconds = 90,
    this.playersReadyCount = 0,
    this.eliminatedPlayers = const [],
    this.lastEliminatedName,
    this.lastEliminatedWasSpy = false,
    this.gameOver = false,
    this.citizensWin = false,
  });

  factory GameState.fromJson(Map<String, dynamic> json) {
    List<String> parseSpyNames() {
      if (json['spyPlayerNames'] != null) {
        return List<String>.from(json['spyPlayerNames'] as List);
      }
      final legacy = json['spyPlayerName'] as String?;
      if (legacy != null && legacy.isNotEmpty) return [legacy];
      return const [];
    }

    List<String> parseCategoryIds() {
      if (json['categoryIds'] != null) {
        return List<String>.from(json['categoryIds'] as List);
      }
      final legacy = json['categoryId'] as String?;
      return legacy != null ? [legacy] : const ['food'];
    }

    return GameState(
      currentPlayerIndex: json['currentPlayerIndex'] as int,
      isRevealed: json['isRevealed'] as bool,
      totalPlayers: json['totalPlayers'] as int,
      secretWord: json['secretWord'] as String,
      isReady: json['isReady'] as bool,
      phase: GamePhase.values.firstWhere((e) => e.name == json['phase']),
      timerSeconds: json['timerSeconds'] as int,
      isPeeking: json['isPeeking'] as bool,
      votedPlayerIndex: json['votedPlayerIndex'] as int?,
      isVotingReady: json['isVotingReady'] as bool,
      spyCaught: json['spyCaught'] as bool,
      spyPlayerNames: parseSpyNames(),
      connectedPlayers: List<String>.from(json['connectedPlayers'] ?? []),
      majorityVotedName: json['majorityVotedName'] as String?,
      sessionActive: json['sessionActive'] as bool? ?? false,
      categoryIds: parseCategoryIds(),
      spyCount: json['spyCount'] as int? ?? 1,
      discussionDurationSeconds:
          json['discussionDurationSeconds'] as int? ?? 90,
      playersReadyCount: json['playersReadyCount'] as int? ?? 0,
      eliminatedPlayers: List<String>.from(json['eliminatedPlayers'] ?? []),
      lastEliminatedName: json['lastEliminatedName'] as String?,
      lastEliminatedWasSpy: json['lastEliminatedWasSpy'] as bool? ?? false,
      gameOver: json['gameOver'] as bool? ?? false,
      citizensWin: json['citizensWin'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentPlayerIndex': currentPlayerIndex,
      'isRevealed': isRevealed,
      'totalPlayers': totalPlayers,
      'secretWord': secretWord,
      'isReady': isReady,
      'phase': phase.name,
      'timerSeconds': timerSeconds,
      'isPeeking': isPeeking,
      'votedPlayerIndex': votedPlayerIndex,
      'isVotingReady': isVotingReady,
      'spyCaught': spyCaught,
      'spyPlayerNames': spyPlayerNames,
      'connectedPlayers': connectedPlayers,
      'majorityVotedName': majorityVotedName,
      'sessionActive': sessionActive,
      'categoryIds': categoryIds,
      'spyCount': spyCount,
      'discussionDurationSeconds': discussionDurationSeconds,
      'playersReadyCount': playersReadyCount,
      'eliminatedPlayers': eliminatedPlayers,
      'lastEliminatedName': lastEliminatedName,
      'lastEliminatedWasSpy': lastEliminatedWasSpy,
      'gameOver': gameOver,
      'citizensWin': citizensWin,
    };
  }

  GameState copyWith({
    int? currentPlayerIndex,
    bool? isRevealed,
    int? totalPlayers,
    String? secretWord,
    bool? isReady,
    GamePhase? phase,
    int? timerSeconds,
    bool? isPeeking,
    int? votedPlayerIndex,
    bool? isVotingReady,
    bool? spyCaught,
    List<String>? spyPlayerNames,
    List<String>? connectedPlayers,
    String? majorityVotedName,
    bool? sessionActive,
    List<String>? categoryIds,
    int? spyCount,
    int? discussionDurationSeconds,
    int? playersReadyCount,
    List<String>? eliminatedPlayers,
    String? lastEliminatedName,
    bool? lastEliminatedWasSpy,
    bool? gameOver,
    bool? citizensWin,
    bool clearVotedPlayer = false,
    bool clearLastEliminated = false,
  }) {
    return GameState(
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
      isRevealed: isRevealed ?? this.isRevealed,
      totalPlayers: totalPlayers ?? this.totalPlayers,
      secretWord: secretWord ?? this.secretWord,
      isReady: isReady ?? this.isReady,
      phase: phase ?? this.phase,
      timerSeconds: timerSeconds ?? this.timerSeconds,
      isPeeking: isPeeking ?? this.isPeeking,
      votedPlayerIndex: clearVotedPlayer ? null : (votedPlayerIndex ?? this.votedPlayerIndex),
      isVotingReady: isVotingReady ?? this.isVotingReady,
      spyCaught: spyCaught ?? this.spyCaught,
      spyPlayerNames: spyPlayerNames ?? this.spyPlayerNames,
      connectedPlayers: connectedPlayers ?? this.connectedPlayers,
      majorityVotedName: majorityVotedName ?? this.majorityVotedName,
      sessionActive: sessionActive ?? this.sessionActive,
      categoryIds: categoryIds ?? this.categoryIds,
      spyCount: spyCount ?? this.spyCount,
      discussionDurationSeconds:
          discussionDurationSeconds ?? this.discussionDurationSeconds,
      playersReadyCount: playersReadyCount ?? this.playersReadyCount,
      eliminatedPlayers: eliminatedPlayers ?? this.eliminatedPlayers,
      lastEliminatedName: clearLastEliminated
          ? null
          : (lastEliminatedName ?? this.lastEliminatedName),
      lastEliminatedWasSpy: lastEliminatedWasSpy ?? this.lastEliminatedWasSpy,
      gameOver: gameOver ?? this.gameOver,
      citizensWin: citizensWin ?? this.citizensWin,
    );
  }

  @override
  List<Object?> get props => [
        currentPlayerIndex,
        isRevealed,
        totalPlayers,
        secretWord,
        isReady,
        phase,
        timerSeconds,
        isPeeking,
        votedPlayerIndex,
        isVotingReady,
        spyCaught,
        spyPlayerNames,
        connectedPlayers,
        majorityVotedName,
        sessionActive,
        categoryIds,
        spyCount,
        discussionDurationSeconds,
        playersReadyCount,
        eliminatedPlayers,
        lastEliminatedName,
        lastEliminatedWasSpy,
        gameOver,
        citizensWin,
      ];
}
