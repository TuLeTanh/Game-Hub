import '../../core/event_bus/event_bus_service.dart';
import '../../core/statistics/statistics_service.dart';
import '../../core/storage/save_repository.dart';
import '../../core/audio/audio_service.dart';
import '../../core/haptic/haptic_service.dart';

class GameContext {
  final String gameId;
  final StatisticsService statistics;
  final AudioService audio;
  final HapticService haptic;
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
