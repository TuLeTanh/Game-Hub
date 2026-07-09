enum GamePublishState {
  installed,
  comingSoon,
}

class LibraryGame {
  final String id;
  final String name;
  final String icon;
  final String category;
  final GamePublishState publishState;
  final bool isFavorite;

  const LibraryGame({
    required this.id,
    required this.name,
    required this.icon,
    required this.category,
    required this.publishState,
    required this.isFavorite,
  });

  LibraryGame copyWith({
    String? id,
    String? name,
    String? icon,
    String? category,
    GamePublishState? publishState,
    bool? isFavorite,
  }) {
    return LibraryGame(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      category: category ?? this.category,
      publishState: publishState ?? this.publishState,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
