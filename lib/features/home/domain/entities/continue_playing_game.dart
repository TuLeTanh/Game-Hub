class ContinuePlayingGame {
  final String id;
  final String name;
  final String icon;
  final int score;
  final DateTime lastPlayed;

  const ContinuePlayingGame({
    required this.id,
    required this.name,
    required this.icon,
    required this.score,
    required this.lastPlayed,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContinuePlayingGame &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          icon == other.icon &&
          score == other.score &&
          lastPlayed == other.lastPlayed;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      icon.hashCode ^
      score.hashCode ^
      lastPlayed.hashCode;
}
