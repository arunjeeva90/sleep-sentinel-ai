import 'package:intl/intl.dart';

/// Utility functions for date and time formatting.
class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _dateFormat = DateFormat('MMM d, yyyy');
  static final DateFormat _shortDateFormat = DateFormat('MMM d');
  static final DateFormat _fullFormat = DateFormat('MMM d, yyyy HH:mm');

  /// Formats a DateTime as time only (e.g., "22:30").
  static String formatTime(DateTime dateTime) => _timeFormat.format(dateTime);

  /// Formats a DateTime as date only (e.g., "Jan 15, 2024").
  static String formatDate(DateTime dateTime) => _dateFormat.format(dateTime);

  /// Formats a DateTime as short date (e.g., "Jan 15").
  static String formatShortDate(DateTime dateTime) =>
      _shortDateFormat.format(dateTime);

  /// Formats a DateTime as full date and time.
  static String formatFull(DateTime dateTime) => _fullFormat.format(dateTime);

  /// Formats a Duration as hours and minutes (e.g., "7h 30m").
  static String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }
}
