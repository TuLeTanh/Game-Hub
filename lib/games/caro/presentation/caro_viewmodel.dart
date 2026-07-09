import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/event_bus/event_bus_service.dart';
import '../../game_sdk/game_context.dart';
import '../domain/entities/caro_state.dart';
import '../domain/usecases/play_caro_usecase.dart';

part 'caro_viewmodel.g.dart';

@riverpod
class CaroViewModel extends _$CaroViewModel {
  late GameContext _context;
  late PlayCaroUseCase _useCase;
  DateTime? _gameStartTime;
  double _accumulatedDurationSeconds = 0;

  @override
  CaroGameState build(GameContext context) {
    _context = context;
    _useCase = PlayCaroUseCase(boardSize: 15);
    _gameStartTime = DateTime.now();

    // Nạp lại trạng thái nếu có save cũ dở dang
    _initGame();
    return _useCase.state;
  }

  Future<void> _initGame() async {
    final saved = await _context.storage.loadGameState('caro_save_state');
    if (saved != null) {
      _useCase.resumeGame(CaroGameState.fromJson(saved.state));
      state = _useCase.state;
    }
  }

  /// Đánh cờ tại toạ độ x, y
  void placePiece(int x, int y) {
    if (_useCase.state.winner != null) return;

    final finished = _useCase.placePiece(x, y);
    state = _useCase.state;

    if (!finished) {
      // Auto Save ván cờ sau mỗi nước đi
      _context.storage.saveGameState('caro_save_state', _useCase.state.toJson());
    } else {
      _handleGameOver();
    }
  }

  /// Khởi động lại game
  void restartGame() {
    _accumulatedDurationSeconds = 0;
    _gameStartTime = DateTime.now();

    _useCase.startNewGame(boardSize: 15);
    state = _useCase.state;

    _context.storage.clearGameState('caro_save_state');
  }

  /// Tạm dừng game
  void pauseGame() {
    if (_gameStartTime != null) {
      _accumulatedDurationSeconds += DateTime.now().difference(_gameStartTime!).inMilliseconds / 1000.0;
      _gameStartTime = null;
    }
    _context.storage.saveGameState('caro_save_state', _useCase.state.toJson());
  }

  /// Chơi tiếp game
  void resumeGame() {
    _gameStartTime = DateTime.now();
  }

  void _handleGameOver() {
    if (_gameStartTime != null) {
      _accumulatedDurationSeconds += DateTime.now().difference(_gameStartTime!).inMilliseconds / 1000.0;
      _gameStartTime = null;
    }

    final duration = Duration(milliseconds: (_accumulatedDurationSeconds * 1000).toInt());

    // 1. Gửi sự kiện kết thúc ván chơi qua Event Bus để platform ghi nhận
    _context.eventBus.fire(
      GameFinishedEvent(
        gameId: _context.gameId,
        score: state.winner == 'X' ? 100 : (state.winner == 'O' ? 50 : 0),
        duration: duration,
        finishedAt: DateTime.now(),
      ),
    );

    // 2. Xóa trạng thái lưu trữ ván cờ hiện tại
    _context.storage.clearGameState('caro_save_state');
  }
}
