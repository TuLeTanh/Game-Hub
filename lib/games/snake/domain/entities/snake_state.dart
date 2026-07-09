enum SnakeDirection {
  up,
  down,
  left,
  right,
}

class GridPosition {
  final int x;
  final int y;

  const GridPosition({
    required this.x,
    required this.y,
  });

  Map<String, dynamic> toJson() => {
        'x': x,
        'y': y,
      };

  factory GridPosition.fromJson(Map<String, dynamic> json) {
    return GridPosition(
      x: json['x'] as int,
      y: json['y'] as int,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GridPosition &&
          runtimeType == other.runtimeType &&
          x == other.x &&
          y == other.y;

  @override
  int get hashCode => x.hashCode ^ y.hashCode;
}

class SnakeEntity {
  List<GridPosition> body;
  SnakeDirection direction;
  bool isAlive;

  SnakeEntity({
    required this.body,
    required this.direction,
    required this.isAlive,
  });

  SnakeEntity copyWith({
    List<GridPosition>? body,
    SnakeDirection? direction,
    bool? isAlive,
  }) {
    return SnakeEntity(
      body: body ?? List.from(this.body),
      direction: direction ?? this.direction,
      isAlive: isAlive ?? this.isAlive,
    );
  }

  Map<String, dynamic> toJson() => {
        'body': body.map((pos) => pos.toJson()).toList(),
        'direction': direction.name,
        'isAlive': isAlive,
      };

  factory SnakeEntity.fromJson(Map<String, dynamic> json) {
    final bodyList = (json['body'] as List)
        .map((item) => GridPosition.fromJson(item as Map<String, dynamic>))
        .toList();
    
    return SnakeEntity(
      body: bodyList,
      direction: SnakeDirection.values.byName(json['direction'] as String),
      isAlive: json['isAlive'] as bool,
    );
  }

  /// Di chuyển thân rắn, nếu grow là true thì rắn sẽ dài ra
  void move({required bool grow}) {
    if (!isAlive || body.isEmpty) return;
    
    final head = body.first;
    GridPosition newHead;
    switch (direction) {
      case SnakeDirection.up:
        newHead = GridPosition(x: head.x, y: head.y - 1);
        break;
      case SnakeDirection.down:
        newHead = GridPosition(x: head.x, y: head.y + 1);
        break;
      case SnakeDirection.left:
        newHead = GridPosition(x: head.x - 1, y: head.y);
        break;
      case SnakeDirection.right:
        newHead = GridPosition(x: head.x + 1, y: head.y);
        break;
    }

    body.insert(0, newHead);
    if (!grow) {
      body.removeLast();
    }
  }

  /// Kiểm tra va chạm với chính thân mình
  bool checkSelfCollision() {
    if (body.isEmpty) return false;
    final head = body.first;
    
    for (int i = 1; i < body.length; i++) {
      if (body[i] == head) {
        return true;
      }
    }
    return false;
  }
}

class SnakeGameState {
  final SnakeEntity snake;
  GridPosition food;
  int score;
  final int boardSize;
  final bool isPlaying;

  SnakeGameState({
    required this.snake,
    required this.food,
    required this.score,
    required this.boardSize,
    this.isPlaying = false,
  });

  SnakeGameState copyWith({
    SnakeEntity? snake,
    GridPosition? food,
    int? score,
    int? boardSize,
    bool? isPlaying,
  }) {
    return SnakeGameState(
      snake: snake ?? this.snake.copyWith(),
      food: food ?? this.food,
      score: score ?? this.score,
      boardSize: boardSize ?? this.boardSize,
      isPlaying: isPlaying ?? this.isPlaying,
    );
  }

  Map<String, dynamic> toJson() => {
        'snake': snake.toJson(),
        'food': food.toJson(),
        'score': score,
        'boardSize': boardSize,
        'isPlaying': isPlaying,
      };

  factory SnakeGameState.fromJson(Map<String, dynamic> json) {
    return SnakeGameState(
      snake: SnakeEntity.fromJson(json['snake'] as Map<String, dynamic>),
      food: GridPosition.fromJson(json['food'] as Map<String, dynamic>),
      score: json['score'] as int,
      boardSize: json['boardSize'] as int,
      isPlaying: json['isPlaying'] as bool? ?? false,
    );
  }
}
