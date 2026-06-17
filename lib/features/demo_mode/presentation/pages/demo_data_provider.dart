import '../../../../domain/entities/entities.dart';

/// Provides sample demo data for demonstration purposes.
///
/// This data allows users to explore the UI and features without
/// needing to run an actual monitoring session.
class DemoDataProvider {
  DemoDataProvider._();

  static final DateTime _baseDate = DateTime(2024, 1, 15);

  /// Sample sleep sessions for the last 7 days.
  static List<SleepSession> get sampleSessions {
    return List.generate(7, (i) {
      final date = _baseDate.subtract(Duration(days: i));
      final startTime = DateTime(date.year, date.month, date.day, 22, 30);
      final endTime = startTime.add(Duration(hours: 7, minutes: 30 + i * 5));
      return SleepSession(
        id: 'demo_session_$i',
        startTime: startTime,
        endTime: endTime,
        totalDuration: endTime.difference(startTime),
        snoreEventCount: 12 + i * 3,
        breathingDisturbanceCount: 2 + (i % 3),
        wakeEventCount: 1 + (i % 2),
        movementEventCount: 5 + i,
        overallSleepQualityScore: 0.65 + (i * 0.03),
        riskScore: 0.3 + (i * 0.05),
        riskLevel: i < 3 ? 'low' : (i < 5 ? 'moderate' : 'low'),
        isActive: false,
        createdAt: startTime,
      );
    });
  }

  /// Sample snore events for a demo session.
  static List<SnoreEvent> get sampleSnoreEvents {
    final session = sampleSessions.first;
    return List.generate(12, (i) {
      return SnoreEvent(
        id: 'demo_snore_$i',
        sessionId: session.id,
        timestamp: session.startTime.add(Duration(minutes: 30 + i * 25)),
        duration: Duration(seconds: 5 + i * 2),
        confidence: 0.75 + (i * 0.02),
        intensity: 0.3 + (i * 0.05),
        intensityLabel: i < 4 ? 'mild' : (i < 8 ? 'moderate' : 'heavy'),
        frequencyHz: 120.0 + i * 15,
      );
    });
  }

  /// Sample breathing disturbances for a demo session.
  static List<SuspectedBreathingDisturbance> get sampleBreathingDisturbances {
    final session = sampleSessions.first;
    return [
      SuspectedBreathingDisturbance(
        id: 'demo_breathing_0',
        sessionId: session.id,
        timestamp: session.startTime.add(const Duration(hours: 2, minutes: 15)),
        duration: const Duration(seconds: 12),
        confidence: 0.72,
        silenceDuration: const Duration(seconds: 10),
        preEventIntensity: 0.6,
        postEventIntensity: 0.8,
        severityEstimate: 'mild',
      ),
      SuspectedBreathingDisturbance(
        id: 'demo_breathing_1',
        sessionId: session.id,
        timestamp: session.startTime.add(const Duration(hours: 4, minutes: 30)),
        duration: const Duration(seconds: 18),
        confidence: 0.81,
        silenceDuration: const Duration(seconds: 15),
        preEventIntensity: 0.7,
        postEventIntensity: 0.9,
        severityEstimate: 'moderate',
      ),
    ];
  }

  /// Sample wake events for a demo session.
  static List<WakeEvent> get sampleWakeEvents {
    final session = sampleSessions.first;
    return [
      WakeEvent(
        id: 'demo_wake_0',
        sessionId: session.id,
        timestamp: session.startTime.add(const Duration(hours: 3)),
        duration: const Duration(minutes: 5),
        confidence: 0.85,
        possibleCause: 'breathing_event',
      ),
    ];
  }

  /// Sample movement events for a demo session.
  static List<MovementEvent> get sampleMovementEvents {
    final session = sampleSessions.first;
    return List.generate(5, (i) {
      return MovementEvent(
        id: 'demo_movement_$i',
        sessionId: session.id,
        timestamp: session.startTime.add(Duration(hours: 1 + i, minutes: 20)),
        duration: Duration(seconds: 3 + i * 2),
        intensity: 0.2 + (i * 0.15),
        movementType:
            i % 2 == 0 ? 'toss_and_turn' : 'position_change',
      );
    });
  }

  /// Sample nightly sleep report.
  static NightlySleepReport get sampleReport {
    final session = sampleSessions.first;
    return NightlySleepReport(
      id: 'demo_report_0',
      sessionId: session.id,
      generatedAt: session.endTime!.add(const Duration(minutes: 1)),
      totalSleepTime: const Duration(hours: 6, minutes: 45),
      timeInBed: const Duration(hours: 7, minutes: 30),
      sleepEfficiency: 0.90,
      totalSnoreEvents: 12,
      totalSnoreDuration: const Duration(minutes: 18),
      totalBreathingDisturbances: 2,
      totalWakeEvents: 1,
      totalMovementEvents: 5,
      overallQualityScore: 0.72,
      riskScore: 0.35,
      riskLevel: 'moderate',
      summary:
          'Moderate snoring detected throughout the night with 2 suspected '
          'breathing disturbances. Consider discussing with a healthcare '
          'professional if this pattern persists.',
      recommendations: const [
        'Consider a sleep position change to reduce snoring',
        'Maintain consistent sleep schedule',
        'Discuss recurring breathing disturbances with your doctor',
      ],
    );
  }

  /// Sample trend summary for 7 days.
  static TrendSummary get sampleTrendSummary {
    return TrendSummary(
      id: 'demo_trend_0',
      periodStart: _baseDate.subtract(const Duration(days: 6)),
      periodEnd: _baseDate,
      totalNights: 7,
      averageSleepQuality: 0.71,
      averageRiskScore: 0.38,
      averageSnoreEventsPerNight: 18.5,
      averageBreathingDisturbancesPerNight: 2.4,
      averageSleepDuration: const Duration(hours: 7, minutes: 15),
      sleepEfficiencyTrend: 0.02,
      overallTrend: 'stable',
    );
  }

  /// Sample morning check-in.
  static MorningCheckIn get sampleMorningCheckIn {
    final session = sampleSessions.first;
    return MorningCheckIn(
      id: 'demo_checkin_0',
      sessionId: session.id,
      timestamp: session.endTime!.add(const Duration(minutes: 15)),
      sleepQualityRating: 3,
      wokeUpRefreshed: false,
      noticedSnoring: false,
      partnerReportedSnoring: true,
      feltChokingOrGasping: false,
      hadDryMouth: true,
      hadHeadache: false,
      notes: 'Partner mentioned loud snoring around 2am.',
    );
  }

  /// Sample user profile.
  static UserProfile get sampleUserProfile {
    return UserProfile(
      id: 'demo_user_0',
      name: 'Demo User',
      age: 42,
      weightKg: 85.0,
      heightCm: 175.0,
      gender: 'male',
      hasBeenDiagnosedWithSleepApnea: false,
      snoresRegularly: true,
      hasHighBloodPressure: false,
      createdAt: _baseDate.subtract(const Duration(days: 30)),
      updatedAt: _baseDate,
    );
  }

  /// Sample app settings (defaults).
  static AppSettings get sampleSettings {
    return const AppSettings(
      isDarkMode: true,
      snippetsEnabled: false,
      maxSnippetDurationSeconds: 15,
      monitoringSensitivity: 'medium',
      notificationsEnabled: true,
      morningCheckInReminder: true,
      weeklyReportNotification: true,
      showRiskIndicators: true,
      demoMode: true,
    );
  }
}
