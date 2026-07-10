class AchievementCondition {
  final String type;
  final int value;

  const AchievementCondition({required this.type, required this.value});

  factory AchievementCondition.fromJson(Map<String, dynamic> json) {
    return AchievementCondition(
      type: json['type'] as String,
      value: json['value'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'value': value,
    };
  }
}

class AchievementDefinition {
  final String id;
  final String title;
  final String description;
  final String icon;
  final String? gameId;
  final AchievementCondition condition;

  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.gameId,
    required this.condition,
  });

  factory AchievementDefinition.fromJson(Map<String, dynamic> json) {
    return AchievementDefinition(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      gameId: json['gameId'] as String?,
      condition: AchievementCondition.fromJson(json['condition'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'gameId': gameId,
      'condition': condition.toJson(),
    };
  }
}

class AchievementProgress {
  final AchievementDefinition definition;
  final bool unlocked;
  final DateTime? unlockedAt;

  const AchievementProgress({
    required this.definition,
    required this.unlocked,
    this.unlockedAt,
  });
}
