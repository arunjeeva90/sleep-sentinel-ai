import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

import 'tables.dart';

export 'tables.dart';

/// The app database using Drift with SQLite.
///
/// Tables cover: sleep sessions, snore events, breathing disturbances,
/// wake events, movement events, morning check-ins, user profiles,
/// nightly reports, event snippets, and app settings.
///
/// Note: To generate the database code, run:
/// `dart run build_runner build`
///
/// This will generate the `database.g.dart` file with query classes.
class AppDatabase {
  static const int schemaVersion = 1;

  /// The database tables defined in this schema.
  static final List<Type> tables = [
    SleepSessions,
    SnoreEvents,
    BreathingDisturbances,
    WakeEvents,
    MovementEvents,
    MorningCheckIns,
    UserProfiles,
    NightlySleepReports,
    EventSnippets,
    AppSettingsTable,
  ];

  /// The lazy database connection.
  final LazyDatabase connection;

  AppDatabase() : connection = _openConnection();

  AppDatabase.forTesting(QueryExecutor executor)
      : connection = LazyDatabase(() async => executor);

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'sleep_sentinel.db'));
      return NativeDatabase.createInBackground(file);
    });
  }
}
