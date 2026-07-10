class GameStatsData {
  final String gameId;
  final String displayName;
  final String icon;
  final int highScore;
  final int gamesPlayed;
  final int totalPlayTimeSeconds;

  const GameStatsData({
    required this.gameId,
    required this.displayName,
    required this.icon,
    required this.highScore,
    required this.gamesPlayed,
    required this.totalPlayTimeSeconds,
  });
}

class GlobalAndGameStats {
  final int totalGamesPlayed;
  final int totalPlayTimeSeconds;
  final String favoriteGame;
  final int currentStreak;
  final int longestStreak;
  final List<GameStatsData> gameStats;

  const GlobalAndGameStats({
    required this.totalGamesPlayed,
    required this.totalPlayTimeSeconds,
    required this.favoriteGame,
    required this.currentStreak,
    required this.longestStreak,
    required this.gameStats,
  });
}
