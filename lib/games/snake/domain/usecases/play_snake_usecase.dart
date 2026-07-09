import 'dart:math';

import '../entities/snake_state.dart';

class PlaySnakeUseCase {
  late SnakeGameState state;

  PlaySnakeUseCase({int boardSize = 15}) {
    _reset(boardSize);
  }

  void startNewGame({int boardSize = 15}) {
    _reset(boardSize);
  }

  void resumeGame(SnakeGameState loadedState) {
    state = loadedState;
  }

  void _reset(int boardSize) {
    final snake = SnakeEntity(
      body: [
        const GridPosition(x: 5, y: 5),
        const GridPosition(x: 4, y: 5),
        const GridPosition(x: 3, y: 5),
      ],
      direction: SnakeDirection.right,
      isAlive: true,
    );
    const food = GridPosition(x: 10, y: 5);
    state = SnakeGameState(
      snake: snake,
      food: food,
      score: 0,
      boardSize: boardSize,
    );
  }

  /// Thay đổi hướng di chuyển (chống quay 180 độ đột ngột)
  void changeDirection(SnakeDirection newDir) {
    if (!state.snake.isAlive) return;

    final current = state.snake.direction;
    if (current == SnakeDirection.up && newDir == SnakeDirection.down) return;
    if (current == SnakeDirection.down && newDir == SnakeDirection.up) return;
    if (current == SnakeDirection.left && newDir == SnakeDirection.right) return;
    if (current == SnakeDirection.right && newDir == SnakeDirection.left) return;

    state.snake.direction = newDir;
  }

  /// Nhịp nhảy bước di chuyển
  bool step() {
    if (!state.snake.isAlive) return false;

    final head = state.snake.body.first;
    GridPosition nextHead;
    switch (state.snake.direction) {
      case SnakeDirection.up:
        nextHead = GridPosition(x: head.x, y: head.y - 1);
        break;
      case SnakeDirection.down:
        nextHead = GridPosition(x: head.x, y: head.y + 1);
        break;
      case SnakeDirection.left:
        nextHead = GridPosition(x: head.x - 1, y: head.y);
        break;
      case SnakeDirection.right:
        nextHead = GridPosition(x: head.x + 1, y: head.y);
        break;
    }

    final willEat = (nextHead == state.food);

    // Di chuyển rắn
    state.snake.move(grow: willEat);

    // Kiểm tra va chạm đâm biên hoặc tự cắn đuôi
    final newHead = state.snake.body.first;
    final hitWall = newHead.x < 0 ||
        newHead.x >= state.boardSize ||
        newHead.y < 0 ||
        newHead.y >= state.boardSize;
    final hitSelf = state.snake.checkSelfCollision();

    if (hitWall || hitSelf) {
      state.snake.isAlive = false;
      return false;
    }

    if (willEat) {
      state.score += 10;
      _spawnFood();
      return true;
    }

    return false;
  }

  void _spawnFood() {
    final rand = Random();
    GridPosition newFood;
    do {
      final x = rand.nextInt(state.boardSize);
      final y = rand.nextInt(state.boardSize);
      newFood = GridPosition(x: x, y: y);
    } while (state.snake.body.contains(newFood));

    state.food = newFood;
  }
}
