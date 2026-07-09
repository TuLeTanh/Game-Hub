import '../../../snake/domain/entities/snake_state.dart'; // Sử dụng GridPosition chung


class CaroGameState {
  final List<List<String?>> board;
  final String activeTurn; // 'X' hoặc 'O'
  final String? winner;    // 'X', 'O', 'draw' hoặc null
  final List<GridPosition> winningLine;
  final int boardSize;
  final int moveCount;

  CaroGameState({
    required this.board,
    required this.activeTurn,
    required this.winner,
    required this.winningLine,
    required this.boardSize,
    required this.moveCount,
  });

  Map<String, dynamic> toJson() {
    final moves = <String, String>{};
    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        final cell = board[r][c];
        if (cell != null) {
          moves['$r,$c'] = cell;
        }
      }
    }
    return {
      'moves': moves,
      'activeTurn': activeTurn,
      'winner': winner,
      'winningLine': winningLine.map((pos) => pos.toJson()).toList(),
      'boardSize': boardSize,
      'moveCount': moveCount,
    };
  }

  factory CaroGameState.fromJson(Map<String, dynamic> json) {
    final boardSize = json['boardSize'] as int? ?? 200;
    final boardList = List.generate(boardSize, (_) => List<String?>.filled(boardSize, null));
    int loadedMoveCount = json['moveCount'] as int? ?? 0;

    if (json['moves'] != null) {
      final moves = Map<String, dynamic>.from(json['moves'] as Map);
      moves.forEach((key, value) {
        final parts = key.split(',');
        if (parts.length == 2) {
          final r = int.parse(parts[0]);
          final c = int.parse(parts[1]);
          if (r >= 0 && r < boardSize && c >= 0 && c < boardSize) {
            boardList[r][c] = value as String;
          }
        }
      });
      if (json['moveCount'] == null) {
        loadedMoveCount = moves.length;
      }
    } else if (json['board'] != null) {
      // Legacy support
      final boardJson = json['board'] as List;
      int tempCount = 0;
      for (int r = 0; r < boardJson.length; r++) {
        final rowList = boardJson[r] as List;
        for (int c = 0; c < rowList.length; c++) {
          if (r < boardSize && c < boardSize) {
            final cell = rowList[c] as String?;
            boardList[r][c] = cell;
            if (cell != null) {
              tempCount++;
            }
          }
        }
      }
      if (json['moveCount'] == null) {
        loadedMoveCount = tempCount;
      }
    }

    final winLineJson = json['winningLine'] as List? ?? [];
    final winLine = winLineJson
        .map((pos) => GridPosition.fromJson(pos as Map<String, dynamic>))
        .toList();

    return CaroGameState(
      board: boardList,
      activeTurn: json['activeTurn'] as String? ?? 'X',
      winner: json['winner'] as String?,
      winningLine: winLine,
      boardSize: boardSize,
      moveCount: loadedMoveCount,
    );
  }
}
