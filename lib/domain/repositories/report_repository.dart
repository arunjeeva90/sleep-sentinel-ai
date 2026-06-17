import '../entities/nightly_sleep_report.dart';
import '../entities/doctor_report.dart';
import '../entities/trend_summary.dart';

/// Repository interface for sleep reports and trends.
abstract class ReportRepository {
  Future<NightlySleepReport?> getReportForSession(String sessionId);
  Future<List<NightlySleepReport>> getReportsInRange(
      DateTime start, DateTime end);
  Future<void> saveReport(NightlySleepReport report);
  Future<TrendSummary?> getTrendSummary(DateTime start, DateTime end);
  Future<DoctorReport> generateDoctorReport(DateTime start, DateTime end);
}
