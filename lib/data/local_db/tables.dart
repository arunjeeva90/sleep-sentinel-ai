import 'package:drift/drift.dart';

/// Sleep sessions table
class SleepSessions extends Table {
  TextColumn get id => text()();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime().nullable()();
  IntColumn get totalDurationMinutes => integer().nullable()();
  IntColumn get snoreEventCount => integer().withDefault(const Constant(0))();
  IntColumn get breathingDisturbanceCount =>
      integer().withDefault(const Constant(0))();
  IntColumn get wakeEventCount => integer().withDefault(const Constant(0))();
  IntColumn get movementEventCount =>
      integer().withDefault(const Constant(0))();
  RealColumn get overallSleepQualityScore => real().nullable()();
  RealColumn get riskScore => real().nullable()();
  TextColumn get riskLevel => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Snore events table
class SnoreEvents extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(SleepSessions, #id)();
  DateTimeColumn get timestamp => dateTime()();
  IntColumn get durationMs => integer()();
  RealColumn get confidence => real()();
  RealColumn get intensity => real()();
  TextColumn get intensityLabel => text().nullable()();
  RealColumn get frequencyHz => real().nullable()();
  TextColumn get snippetPath => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Suspected breathing disturbances table
class BreathingDisturbances extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(SleepSessions, #id)();
  DateTimeColumn get timestamp => dateTime()();
  IntColumn get durationMs => integer()();
  RealColumn get confidence => real()();
  IntColumn get silenceDurationMs => integer().nullable()();
  RealColumn get preEventIntensity => real().nullable()();
  RealColumn get postEventIntensity => real().nullable()();
  TextColumn get severityEstimate => text().nullable()();
  TextColumn get snippetPath => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Wake events table
class WakeEvents extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(SleepSessions, #id)();
  DateTimeColumn get timestamp => dateTime()();
  IntColumn get durationMs => integer()();
  RealColumn get confidence => real()();
  TextColumn get possibleCause => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Movement events table
class MovementEvents extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(SleepSessions, #id)();
  DateTimeColumn get timestamp => dateTime()();
  IntColumn get durationMs => integer()();
  RealColumn get intensity => real()();
  TextColumn get movementType => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Morning check-ins table
class MorningCheckIns extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(SleepSessions, #id)();
  DateTimeColumn get timestamp => dateTime()();
  IntColumn get sleepQualityRating => integer()();
  BoolColumn get wokeUpRefreshed =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get noticedSnoring =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get partnerReportedSnoring =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get feltChokingOrGasping =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get hadDryMouth =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get hadHeadache =>
      boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// User profiles table
class UserProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().nullable()();
  IntColumn get age => integer().nullable()();
  RealColumn get weightKg => real().nullable()();
  RealColumn get heightCm => real().nullable()();
  TextColumn get gender => text().nullable()();
  BoolColumn get hasBeenDiagnosedWithSleepApnea =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get snoresRegularly =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get hasHighBloodPressure =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Nightly sleep reports table
class NightlySleepReports extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(SleepSessions, #id)();
  DateTimeColumn get generatedAt => dateTime()();
  IntColumn get totalSleepTimeMinutes => integer()();
  IntColumn get timeInBedMinutes => integer()();
  RealColumn get sleepEfficiency => real()();
  IntColumn get totalSnoreEvents =>
      integer().withDefault(const Constant(0))();
  IntColumn get totalSnoreDurationMs =>
      integer().withDefault(const Constant(0))();
  IntColumn get totalBreathingDisturbances =>
      integer().withDefault(const Constant(0))();
  IntColumn get totalWakeEvents =>
      integer().withDefault(const Constant(0))();
  IntColumn get totalMovementEvents =>
      integer().withDefault(const Constant(0))();
  RealColumn get overallQualityScore => real()();
  RealColumn get riskScore => real()();
  TextColumn get riskLevel => text()();
  TextColumn get summary => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Event snippet metadata table
class EventSnippets extends Table {
  TextColumn get id => text()();
  TextColumn get eventId => text()();
  TextColumn get eventType => text()();
  TextColumn get filePath => text()();
  IntColumn get durationMs => integer()();
  IntColumn get sampleRate =>
      integer().withDefault(const Constant(16000))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  BoolColumn get isEncrypted =>
      boolean().withDefault(const Constant(true))();
  IntColumn get fileSizeBytes => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// App settings table (single row)
class AppSettingsTable extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  BoolColumn get isDarkMode =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get snippetsEnabled =>
      boolean().withDefault(const Constant(false))();
  IntColumn get maxSnippetDurationSeconds =>
      integer().withDefault(const Constant(15))();
  TextColumn get monitoringSensitivity =>
      text().withDefault(const Constant('medium'))();
  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get morningCheckInReminder =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get weeklyReportNotification =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get showRiskIndicators =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get demoMode =>
      boolean().withDefault(const Constant(false))();
  TextColumn get selectedLanguage => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
