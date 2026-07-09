import '../../core/event_bus/event_bus_service.dart';
import '../../core/statistics/statistics_service.dart';
import '../../core/storage/save_repository.dart';

class GameContext {
  final String gameId;
  final StatisticsService statistics;
  final Object audio;  // Placeholder dịch vụ âm thanh
  final Object haptic; // Placeholder dịch vụ phản hồi rung
  final EventBusService eventBus;
  final SaveRepository storage;

  const GameContext({
    required this.gameId,
    required this.statistics,
    required this.audio,
    required this.haptic,
    required this.eventBus,
    required this.storage,
  });
}
