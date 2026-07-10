import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class AppEvent {
  const AppEvent();
}

class GameFinishedEvent extends AppEvent {
  final String gameId;
  final int score;
  final Duration duration;
  final DateTime finishedAt;
  final String? result; // 'win' | 'loss' | 'draw'

  const GameFinishedEvent({
    required this.gameId,
    required this.score,
    required this.duration,
    required this.finishedAt,
    this.result,
  });
}

class EventBusService {
  final _controller = StreamController<AppEvent>.broadcast();

  /// Lắng nghe các sự kiện kiểu T cụ thể trên Event Bus
  Stream<T> on<T extends AppEvent>() {
    return _controller.stream.where((event) => event is T).cast<T>();
  }

  /// Phát một sự kiện lên Event Bus
  void fire(AppEvent event) {
    _controller.add(event);
  }

  /// Giải phóng bộ nhớ của StreamController
  void dispose() {
    _controller.close();
  }
}

// Khai báo Provider cho EventBusService
final eventBusProvider = Provider<EventBusService>((ref) {
  final bus = EventBusService();
  ref.onDispose(() => bus.dispose());
  return bus;
});
