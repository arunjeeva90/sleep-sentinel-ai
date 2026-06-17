import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/onboarding/presentation/pages/onboarding_page.dart';
import '../features/profile/presentation/pages/health_profile_page.dart';
import '../features/monitoring/presentation/pages/home_dashboard_page.dart';
import '../features/monitoring/presentation/pages/monitoring_page.dart';
import '../features/calibration/presentation/pages/room_calibration_page.dart';
import '../features/monitoring/presentation/pages/morning_checkin_page.dart';
import '../features/sleep_report/presentation/pages/sleep_report_page.dart';
import '../features/trends/presentation/pages/trends_page.dart';
import '../features/events/presentation/pages/event_details_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';
import '../features/doctor_export/presentation/pages/doctor_report_export_page.dart';

/// Route names for the application.
class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String healthProfile = '/health-profile';
  static const String homeDashboard = '/';
  static const String monitoring = '/monitoring';
  static const String roomCalibration = '/room-calibration';
  static const String morningCheckin = '/morning-checkin';
  static const String sleepReport = '/sleep-report';
  static const String trends = '/trends';
  static const String eventDetails = '/event-details';
  static const String settings = '/settings';
  static const String doctorReportExport = '/doctor-report-export';
}

/// Application router configuration using go_router.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.homeDashboard,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.onboarding,
      name: 'onboarding',
      builder: (BuildContext context, GoRouterState state) {
        return const OnboardingPage();
      },
    ),
    GoRoute(
      path: AppRoutes.healthProfile,
      name: 'healthProfile',
      builder: (BuildContext context, GoRouterState state) {
        return const HealthProfilePage();
      },
    ),
    GoRoute(
      path: AppRoutes.homeDashboard,
      name: 'homeDashboard',
      builder: (BuildContext context, GoRouterState state) {
        return const HomeDashboardPage();
      },
    ),
    GoRoute(
      path: AppRoutes.monitoring,
      name: 'monitoring',
      builder: (BuildContext context, GoRouterState state) {
        return const MonitoringPage();
      },
    ),
    GoRoute(
      path: AppRoutes.roomCalibration,
      name: 'roomCalibration',
      builder: (BuildContext context, GoRouterState state) {
        return const RoomCalibrationPage();
      },
    ),
    GoRoute(
      path: AppRoutes.morningCheckin,
      name: 'morningCheckin',
      builder: (BuildContext context, GoRouterState state) {
        return const MorningCheckinPage();
      },
    ),
    GoRoute(
      path: AppRoutes.sleepReport,
      name: 'sleepReport',
      builder: (BuildContext context, GoRouterState state) {
        return const SleepReportPage();
      },
    ),
    GoRoute(
      path: AppRoutes.trends,
      name: 'trends',
      builder: (BuildContext context, GoRouterState state) {
        return const TrendsPage();
      },
    ),
    GoRoute(
      path: AppRoutes.eventDetails,
      name: 'eventDetails',
      builder: (BuildContext context, GoRouterState state) {
        return const EventDetailsPage();
      },
    ),
    GoRoute(
      path: AppRoutes.settings,
      name: 'settings',
      builder: (BuildContext context, GoRouterState state) {
        return const SettingsPage();
      },
    ),
    GoRoute(
      path: AppRoutes.doctorReportExport,
      name: 'doctorReportExport',
      builder: (BuildContext context, GoRouterState state) {
        return const DoctorReportExportPage();
      },
    ),
  ],
);
