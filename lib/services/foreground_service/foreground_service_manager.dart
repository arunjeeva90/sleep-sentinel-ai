/// Status of the foreground service.
enum ForegroundServiceStatus {
  /// Service is not running.
  stopped,

  /// Service is starting up.
  starting,

  /// Service is actively running (monitoring in progress).
  running,

  /// Service is stopping.
  stopping,
}

/// Manages the Android foreground service for background sleep monitoring.
///
/// On Android, long-running background tasks require a foreground service
/// with a persistent notification. This manager handles:
/// - Starting the foreground service with notification
/// - Updating the notification content during monitoring
/// - Stopping the service when monitoring ends
/// - Keep-alive during monitoring to prevent system killing the process
class ForegroundServiceManager {
  ForegroundServiceStatus _status = ForegroundServiceStatus.stopped;

  /// Notification channel ID for the foreground service.
  static const String notificationChannelId = 'sleep_monitoring_channel';

  /// Notification channel name.
  static const String notificationChannelName = 'Sleep Monitoring';

  /// Notification ID for the persistent notification.
  static const int notificationId = 1001;

  /// Current service status.
  ForegroundServiceStatus get status => _status;

  /// Whether the service is currently running.
  bool get isRunning => _status == ForegroundServiceStatus.running;

  /// Starts the foreground service with a persistent notification.
  ///
  /// This keeps the app running in the background during sleep monitoring.
  /// The notification informs the user that monitoring is active.
  Future<void> startService({
    String title = 'Sleep Monitoring Active',
    String body = 'Monitoring your sleep patterns...',
  }) async {
    if (_status == ForegroundServiceStatus.running) return;

    _status = ForegroundServiceStatus.starting;

    // In production, this would:
    // 1. Create the notification channel (if not exists)
    // 2. Start the Android foreground service
    // 3. Show the persistent notification
    // For now, we simulate the lifecycle.

    _status = ForegroundServiceStatus.running;
  }

  /// Updates the notification content while service is running.
  Future<void> updateNotification({
    String? title,
    String? body,
    int? eventsDetected,
    Duration? elapsed,
  }) async {
    if (_status != ForegroundServiceStatus.running) return;

    // In production, this would update the foreground notification
    // with current monitoring status.
  }

  /// Stops the foreground service and removes the notification.
  Future<void> stopService() async {
    if (_status == ForegroundServiceStatus.stopped) return;

    _status = ForegroundServiceStatus.stopping;

    // In production, this would:
    // 1. Stop the Android foreground service
    // 2. Remove the persistent notification

    _status = ForegroundServiceStatus.stopped;
  }

  /// Disposes resources.
  Future<void> dispose() async {
    await stopService();
  }
}
