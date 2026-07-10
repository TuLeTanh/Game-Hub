import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/event_bus/event_bus_service.dart';
import '../../game_sdk/game_context.dart';
import '../domain/entities/snake_state.dart';
import '../domain/usecases/play_snake_usecase.dart';
import '../../../core/audio/audio_service.dart';

part 'snake_viewmodel.g.dart';

@riverpod
class SnakeViewModel extends _$SnakeViewModel {
  late GameContext _context;
  late PlaySnakeUseCase _useCase;
  Timer? _timer;
  DateTime? _gameStartTime;
  double _accumulatedDurationSeconds = 0;

  @override
  SnakeGameState build(GameContext context) {
    _context = context;
    _useCase = PlaySnakeUseCase(boardSize: 15);
    
    // Đọc lưu cờ cũ từ database drift bằng gameId động
    _initGame();
    return _useCase.state;
  }

  Future<void> _initGame() async {
    final saved = await _context.storage.loadGameState(_context.gameId);
    if (saved != null) {
      _useCase.resumeGame(SnakeGameState.fromJson(saved.state));
      state = _useCase.state.copyWith(isPlaying: false);
    }
  }

  void startGame() {
    if (_useCase.state.snake.isAlive && _timer == null) {
      _gameStartTime = DateTime.now();
      _timer = Timer.periodic(const Duration(milliseconds: 300), (_) {
        _tick();
      });
      state = _useCase.state.copyWith(isPlaying: true);
    }
  }

  void pauseGame() {
    _timer?.cancel();
    _timer = null;
    
    if (_gameStartTime != null) {
      _accumulatedDurationSeconds += DateTime.now().difference(_gameStartTime!).inMilliseconds / 1000.0;
      _gameStartTime = null;
    }

    state = _useCase.state.copyWith(isPlaying: false);
    // Tự động lưu Save Game (Auto Save) xuống SQLite qua drift bằng gameId động
    _context.storage.saveGameState(_context.gameId, state.toJson());
  }

  void restartGame() {
    _timer?.cancel();
    _timer = null;
    _accumulatedDurationSeconds = 0;
    _gameStartTime = null;

    _useCase.startNewGame(boardSize: 15);
    state = _useCase.state.copyWith(isPlaying: false);

    // Xóa save cũ đi bằng gameId động
    _context.storage.clearGameState(_context.gameId);
    startGame();
  }

  void changeDirection(SnakeDirection newDir) {
    _useCase.changeDirection(newDir);
    state = _useCase.state.copyWith(isPlaying: _timer != null);
  }

  void _tick() {
    final ateFood = _useCase.step();
    state = _useCase.state.copyWith(isPlaying: _timer != null);

    if (ateFood) {
      _context.audio.play(SoundEffect.eat);
      _context.haptic.lightImpact();
    }

    // Nhận diện rắn chết
    if (!_useCase.state.snake.isAlive) {
      _handleGameOver();
    }
  }

  void _handleGameOver() {
    _timer?.cancel();
    _timer = null;

    if (_gameStartTime != null) {
      _accumulatedDurationSeconds += DateTime.now().difference(_gameStartTime!).inMilliseconds / 1000.0;
      _gameStartTime = null;
    }

    final duration = Duration(milliseconds: (_accumulatedDurationSeconds * 1000).toInt());

    // Phát âm thanh Game Over
    _context.audio.play(SoundEffect.gameOver);

    // 1. Phát sự kiện kết thúc ván đấu qua Event Bus để platform lưu trữ thống kê
    print('DEBUG: Snake GameFinishedEvent fired. gameId: ${_context.gameId}, score: ${_useCase.state.score}, duration: $duration');
    _context.eventBus.fire(
      GameFinishedEvent(
        gameId: _context.gameId,
        score: _useCase.state.score,
        duration: duration,
        finishedAt: DateTime.now(),
        result: 'loss',
      ),
    );

    state = _useCase.state.copyWith(isPlaying: false);
    // 2. Xoá trạng thái Save Game dở dang bằng gameId động
    _context.storage.clearGameState(_context.gameId);
  }
}
