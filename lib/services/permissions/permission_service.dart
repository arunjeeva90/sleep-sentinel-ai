/// Status of a permission request.
enum PermissionStatus {
  /// Permission has not been requested yet.
  notRequested,

  /// Permission has been granted.
  granted,

  /// Permission has been denied.
  denied,

  /// Permission has been permanently denied (user must go to settings).
  permanentlyDenied,

  /// Permission is restricted by the system.
  restricted,
}

/// Result of a permission request flow.
class PermissionRequestResult {
  final PermissionStatus microphone;
  final PermissionStatus notification;
  final PermissionStatus batteryOptimization;

  const PermissionRequestResult({
    this.microphone = PermissionStatus.notRequested,
    this.notification = PermissionStatus.notRequested,
    this.batteryOptimization = PermissionStatus.notRequested,
  });

  /// Whether all required permissions are granted.
  bool get allGranted =>
      microphone == PermissionStatus.granted &&
      notification == PermissionStatus.granted;

  /// Whether microphone is available (required for core functionality).
  bool get microphoneAvailable => microphone == PermissionStatus.granted;
}

/// Service for handling app permission requests.
///
/// Manages the permission flow for:
/// - Microphone access (required for audio capture)
/// - Notification permission (required for foreground service)
/// - Battery optimization exemption (recommended for reliable monitoring)
class PermissionService {
  PermissionStatus _microphoneStatus = PermissionStatus.notRequested;
  PermissionStatus _notificationStatus = PermissionStatus.notRequested;
  PermissionStatus _batteryStatus = PermissionStatus.notRequested;

  /// Current microphone permission status.
  PermissionStatus get microphoneStatus => _microphoneStatus;

  /// Current notification permission status.
  PermissionStatus get notificationStatus => _notificationStatus;

  /// Current battery optimization exemption status.
  PermissionStatus get batteryOptimizationStatus => _batteryStatus;

  /// Requests microphone permission.
  ///
  /// This is required for audio capture during sleep monitoring.
  Future<PermissionStatus> requestMicrophonePermission() async {
    // In production, uses permission_handler package:
    // final status = await Permission.microphone.request();
    // For now, simulate the request flow.
    _microphoneStatus = PermissionStatus.granted;
    return _microphoneStatus;
  }

  /// Requests notification permission.
  ///
  /// Required for showing the foreground service notification
  /// on Android 13+ (API level 33+).
  Future<PermissionStatus> requestNotificationPermission() async {
    // In production, uses permission_handler package:
    // final status = await Permission.notification.request();
    _notificationStatus = PermissionStatus.granted;
    return _notificationStatus;
  }

  /// Requests battery optimization exemption.
  ///
  /// Recommended to prevent the system from killing the monitoring
  /// service during the night. Not strictly required but improves
  /// reliability on Android.
  Future<PermissionStatus> requestBatteryOptimizationExemption() async {
    // In production, uses permission_handler package:
    // final status = await Permission.ignoreBatteryOptimizations.request();
    _batteryStatus = PermissionStatus.granted;
    return _batteryStatus;
  }

  /// Requests all permissions in sequence.
  ///
  /// Returns the result of all permission requests.
  Future<PermissionRequestResult> requestAllPermissions() async {
    final mic = await requestMicrophonePermission();
    final notif = await requestNotificationPermission();
    final battery = await requestBatteryOptimizationExemption();

    return PermissionRequestResult(
      microphone: mic,
      notification: notif,
      batteryOptimization: battery,
    );
  }

  /// Checks current status of all permissions without requesting.
  Future<PermissionRequestResult> checkPermissions() async {
    // In production, checks current status without prompting
    return PermissionRequestResult(
      microphone: _microphoneStatus,
      notification: _notificationStatus,
      batteryOptimization: _batteryStatus,
    );
  }

  /// Opens app settings so the user can manually grant permissions.
  Future<bool> openAppSettings() async {
    // In production: openAppSettings() from permission_handler
    return true;
  }
}
