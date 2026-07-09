import '../../../snake/domain/entities/snake_state.dart'; // Sử dụng GridPosition chung


class CaroGameState {
  final List<List<String?>> board;
  final String activeTurn; // 'X' hoặc 'O'
  final String? winner;    // 'X', 'O', 'draw' hoặc null
  final List<GridPosition> winningLine;
  final int boardSize;

  CaroGameState({
    required this.board,
    required this.activeTurn,
    required this.winner,
    required this.winningLine,
    required this.boardSize,
  });

  Map<String, dynamic> toJson() => {
        'board': board.map((row) => row.map((cell) => cell).toList()).toList(),
        'activeTurn': activeTurn,
        'winner': winner,
        'winningLine': winningLine.map((pos) => pos.toJson()).toList(),
        'boardSize': boardSize,
      };

  factory CaroGameState.fromJson(Map<String, dynamic> json) {
    final boardJson = json['board'] as List;
    final boardList = boardJson.map((row) {
      return (row as List).map((cell) => cell as String?).toList();
    }).toList();

    final winLineJson = json['winningLine'] as List;
    final winLine = winLineJson
        .map((pos) => GridPosition.fromJson(pos as Map<String, dynamic>))
        .toList();

    return CaroGameState(
      board: boardList,
      activeTurn: json['activeTurn'] as String,
      winner: json['winner'] as String?,
      winningLine: winLine,
      boardSize: json['boardSize'] as int,
    );
  }
}
