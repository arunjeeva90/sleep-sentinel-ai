import 'package:equatable/equatable.dart';

/// Application settings with privacy-first defaults.
class AppSettings extends Equatable {
  final bool isDarkMode;
  final bool snippetsEnabled; // audio snippets - disabled by default for privacy
  final int maxSnippetDurationSeconds; // max 15s per privacy guidelines
  final String monitoringSensitivity; // low, medium, high
  final bool notificationsEnabled;
  final bool morningCheckInReminder;
  final bool weeklyReportNotification;
  final bool showRiskIndicators;
  final bool demoMode;
  final String? selectedLanguage;

  const AppSettings({
    this.isDarkMode = true,
    this.snippetsEnabled = false,
    this.maxSnippetDurationSeconds = 15,
    this.monitoringSensitivity = 'medium',
    this.notificationsEnabled = true,
    this.morningCheckInReminder = true,
    this.weeklyReportNotification = true,
    this.showRiskIndicators = true,
    this.demoMode = false,
    this.selectedLanguage,
  });

  /// Default app settings with privacy-first configuration.
  static const AppSettings defaults = AppSettings();

  AppSettings copyWith({
    bool? isDarkMode,
    bool? snippetsEnabled,
    int? maxSnippetDurationSeconds,
    String? monitoringSensitivity,
    bool? notificationsEnabled,
    bool? morningCheckInReminder,
    bool? weeklyReportNotification,
    bool? showRiskIndicators,
    bool? demoMode,
    String? selectedLanguage,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      snippetsEnabled: snippetsEnabled ?? this.snippetsEnabled,
      maxSnippetDurationSeconds:
          maxSnippetDurationSeconds ?? this.maxSnippetDurationSeconds,
      monitoringSensitivity:
          monitoringSensitivity ?? this.monitoringSensitivity,
      notificationsEnabled:
          notificationsEnabled ?? this.notificationsEnabled,
      morningCheckInReminder:
          morningCheckInReminder ?? this.morningCheckInReminder,
      weeklyReportNotification:
          weeklyReportNotification ?? this.weeklyReportNotification,
      showRiskIndicators: showRiskIndicators ?? this.showRiskIndicators,
      demoMode: demoMode ?? this.demoMode,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
    );
  }

  @override
  List<Object?> get props => [
        isDarkMode,
        snippetsEnabled,
        maxSnippetDurationSeconds,
        monitoringSensitivity,
        notificationsEnabled,
        morningCheckInReminder,
        weeklyReportNotification,
        showRiskIndicators,
        demoMode,
        selectedLanguage,
      ];
}
