import '../../../snake/domain/entities/snake_state.dart';

import '../entities/caro_state.dart';

class PlayCaroUseCase {
  late CaroGameState state;

  PlayCaroUseCase({int boardSize = 15}) {
    _reset(boardSize);
  }

  void startNewGame({int boardSize = 15}) {
    _reset(boardSize);
  }

  void resumeGame(CaroGameState loadedState) {
    state = loadedState;
  }

  void _reset(int boardSize) {
    final board = List.generate(boardSize, (_) => List<String?>.filled(boardSize, null));
    state = CaroGameState(
      board: board,
      activeTurn: 'X',
      winner: null,
      winningLine: [],
      boardSize: boardSize,
      moveCount: 0,
    );
  }

  /// Thực hiện đánh cờ tại tọa độ x, y. Trả về true nếu ván cờ kết thúc (thắng hoặc hòa)
  bool placePiece(int x, int y) {
    if (state.winner != null) return true;
    if (state.board[y][x] != null) return false;

    // Đi quân cờ
    state.board[y][x] = state.activeTurn;
    final nextMoveCount = state.moveCount + 1;

    // Kiểm tra thắng
    final winLine = _checkWin(x, y, state.activeTurn);
    if (winLine != null) {
      state = CaroGameState(
        board: state.board,
        activeTurn: state.activeTurn,
        winner: state.activeTurn,
        winningLine: winLine,
        boardSize: state.boardSize,
        moveCount: nextMoveCount,
      );
      return true;
    }

    // Kiểm tra hòa: tổng số ô đã đánh bằng kích thước tối đa của bàn cờ
    if (nextMoveCount == state.boardSize * state.boardSize) {
      state = CaroGameState(
        board: state.board,
        activeTurn: state.activeTurn,
        winner: 'draw',
        winningLine: [],
        boardSize: state.boardSize,
        moveCount: nextMoveCount,
      );
      return true;
    }

    // Đổi lượt chơi
    final nextTurn = state.activeTurn == 'X' ? 'O' : 'X';
    state = CaroGameState(
      board: state.board,
      activeTurn: nextTurn,
      winner: null,
      winningLine: [],
      boardSize: state.boardSize,
      moveCount: nextMoveCount,
    );
    return false;
  }

  List<GridPosition>? _checkWin(int col, int row, String player) {
    final size = state.boardSize;
    // 4 hướng di chuyển: dọc, ngang, chéo chính (xuống phải), chéo phụ (lên phải)
    final directions = [
      [const Point(0, 1), const Point(0, -1)],   // Dọc
      [const Point(1, 0), const Point(-1, 0)],   // Ngang
      [const Point(1, 1), const Point(-1, -1)],  // Chéo chính
      [const Point(1, -1), const Point(-1, 1)],  // Chéo phụ
    ];

    for (final pair in directions) {
      final List<GridPosition> line = [GridPosition(x: col, y: row)];
      
      for (final dir in pair) {
        int c = col + dir.x;
        int r = row + dir.y;
        while (c >= 0 && c < size && r >= 0 && r < size && state.board[r][c] == player) {
          line.add(GridPosition(x: c, y: r));
          c += dir.x;
          r += dir.y;
        }
      }

      if (line.length >= 5) {
        return line;
      }
    }
    return null;
  }
}

class Point {
  final int x;
  final int y;
  const Point(this.x, this.y);
}
