import '../entities/sleep_session.dart';

/// Repository interface for sleep session data operations.
abstract class SleepSessionRepository {
  Future<SleepSession?> getSession(String id);
  Future<List<SleepSession>> getAllSessions();
  Future<List<SleepSession>> getSessionsInRange(DateTime start, DateTime end);
  Future<SleepSession?> getActiveSession();
  Future<void> saveSession(SleepSession session);
  Future<void> deleteSession(String id);
  Stream<List<SleepSession>> watchAllSessions();
}
