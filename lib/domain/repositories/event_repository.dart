import '../entities/snore_event.dart';
import '../entities/suspected_breathing_disturbance.dart';
import '../entities/wake_event.dart';
import '../entities/movement_event.dart';

/// Repository interface for sleep event data operations.
abstract class EventRepository {
  Future<List<SnoreEvent>> getSnoreEventsForSession(String sessionId);
  Future<List<SuspectedBreathingDisturbance>> getBreathingDisturbancesForSession(
      String sessionId);
  Future<List<WakeEvent>> getWakeEventsForSession(String sessionId);
  Future<List<MovementEvent>> getMovementEventsForSession(String sessionId);

  Future<void> saveSnoreEvent(SnoreEvent event);
  Future<void> saveBreathingDisturbance(SuspectedBreathingDisturbance event);
  Future<void> saveWakeEvent(WakeEvent event);
  Future<void> saveMovementEvent(MovementEvent event);

  Future<void> deleteEventsForSession(String sessionId);
}
