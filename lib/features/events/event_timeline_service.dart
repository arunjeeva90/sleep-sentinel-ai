import 'package:equatable/equatable.dart';

/// Represents a single event in the timeline.
class TimelineEvent extends Equatable {
  /// Unique identifier for the event.
  final String id;

  /// Session this event belongs to.
  final String sessionId;

  /// Type of event (snore, gasp_choke, silence_pause, movement_wake, etc.)
  final String eventType;

  /// When the event occurred.
  final DateTime timestamp;

  /// Duration of the event.
  final Duration duration;

  /// Confidence score (0.0 to 1.0).
  final double confidence;

  /// Whether this event has been marked as a false positive.
  final bool markedFalsePositive;

  /// Optional additional details.
  final Map<String, dynamic>? details;

  const TimelineEvent({
    required this.id,
    required this.sessionId,
    required this.eventType,
    required this.timestamp,
    required this.duration,
    required this.confidence,
    this.markedFalsePositive = false,
    this.details,
  });

  @override
  List<Object?> get props => [
        id,
        sessionId,
        eventType,
        timestamp,
        duration,
        confidence,
        markedFalsePositive,
        details,
      ];
}

/// A group of related events that occurred close together.
class EventGroup extends Equatable {
  /// Events in this group.
  final List<TimelineEvent> events;

  /// Label for the group (e.g., "Snoring Episode", "Breathing Disturbance").
  final String label;

  /// Start time of the group.
  final DateTime startTime;

  /// End time of the group.
  final DateTime endTime;

  /// Combined duration of all events in the group.
  Duration get totalDuration => events.fold(
        Duration.zero,
        (sum, e) => sum + e.duration,
      );

  /// Average confidence of events in the group.
  double get averageConfidence {
    if (events.isEmpty) return 0.0;
    return events.map((e) => e.confidence).reduce((a, b) => a + b) /
        events.length;
  }

  const EventGroup({
    required this.events,
    required this.label,
    required this.startTime,
    required this.endTime,
  });

  @override
  List<Object?> get props => [events, label, startTime, endTime];
}

/// Represents a gap between events in the timeline.
class TimelineGap extends Equatable {
  /// Start of the gap.
  final DateTime startTime;

  /// End of the gap.
  final DateTime endTime;

  /// Duration of the gap.
  Duration get duration => endTime.difference(startTime);

  /// Whether this gap represents quiet sleep (no events).
  final bool isQuietSleep;

  const TimelineGap({
    required this.startTime,
    required this.endTime,
    this.isQuietSleep = true,
  });

  @override
  List<Object?> get props => [startTime, endTime, isQuietSleep];
}

/// Assembled timeline for a sleep session.
class SessionTimeline extends Equatable {
  /// All events in chronological order.
  final List<TimelineEvent> events;

  /// Events grouped by proximity and type.
  final List<EventGroup> groups;

  /// Gaps between event groups.
  final List<TimelineGap> gaps;

  /// Session start time.
  final DateTime sessionStart;

  /// Session end time.
  final DateTime sessionEnd;

  /// Total session duration.
  Duration get totalDuration => sessionEnd.difference(sessionStart);

  /// Total number of events (excluding false positives).
  int get activeEventCount =>
      events.where((e) => !e.markedFalsePositive).length;

  const SessionTimeline({
    required this.events,
    required this.groups,
    required this.gaps,
    required this.sessionStart,
    required this.sessionEnd,
  });

  @override
  List<Object?> get props => [events, groups, gaps, sessionStart, sessionEnd];
}

/// Service that assembles events from a session into a chronological
/// timeline with proper grouping and gap analysis.
class EventTimelineService {
  /// Maximum time gap between events to be considered the same group (minutes).
  final int groupingWindowMinutes;

  EventTimelineService({this.groupingWindowMinutes = 5});

  /// Assembles a session timeline from a list of events.
  ///
  /// Events are:
  /// 1. Sorted chronologically
  /// 2. Grouped by proximity and type
  /// 3. Gaps between groups are identified
  SessionTimeline assembleTimeline({
    required List<TimelineEvent> events,
    required DateTime sessionStart,
    required DateTime sessionEnd,
  }) {
    // Sort events chronologically
    final sorted = List<TimelineEvent>.from(events)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // Group events
    final groups = _groupEvents(sorted);

    // Identify gaps
    final gaps = _identifyGaps(groups, sessionStart, sessionEnd);

    return SessionTimeline(
      events: sorted,
      groups: groups,
      gaps: gaps,
      sessionStart: sessionStart,
      sessionEnd: sessionEnd,
    );
  }

  /// Groups events by proximity and type.
  List<EventGroup> _groupEvents(List<TimelineEvent> sortedEvents) {
    if (sortedEvents.isEmpty) return [];

    final groups = <EventGroup>[];
    List<TimelineEvent> currentGroupEvents = [sortedEvents.first];

    for (int i = 1; i < sortedEvents.length; i++) {
      final gap = sortedEvents[i]
          .timestamp
          .difference(sortedEvents[i - 1].timestamp);

      if (gap.inMinutes <= groupingWindowMinutes &&
          sortedEvents[i].eventType == currentGroupEvents.last.eventType) {
        currentGroupEvents.add(sortedEvents[i]);
      } else {
        // Finalize current group
        groups.add(_createGroup(currentGroupEvents));
        currentGroupEvents = [sortedEvents[i]];
      }
    }

    // Add last group
    if (currentGroupEvents.isNotEmpty) {
      groups.add(_createGroup(currentGroupEvents));
    }

    return groups;
  }

  /// Creates an EventGroup from a list of events.
  EventGroup _createGroup(List<TimelineEvent> events) {
    final firstEvent = events.first;
    final lastEvent = events.last;

    return EventGroup(
      events: events,
      label: _labelForEventType(firstEvent.eventType),
      startTime: firstEvent.timestamp,
      endTime: lastEvent.timestamp.add(lastEvent.duration),
    );
  }

  /// Identifies gaps between event groups.
  List<TimelineGap> _identifyGaps(
    List<EventGroup> groups,
    DateTime sessionStart,
    DateTime sessionEnd,
  ) {
    final gaps = <TimelineGap>[];

    if (groups.isEmpty) {
      gaps.add(TimelineGap(
        startTime: sessionStart,
        endTime: sessionEnd,
        isQuietSleep: true,
      ));
      return gaps;
    }

    // Gap before first group
    if (groups.first.startTime.isAfter(sessionStart)) {
      gaps.add(TimelineGap(
        startTime: sessionStart,
        endTime: groups.first.startTime,
        isQuietSleep: true,
      ));
    }

    // Gaps between groups
    for (int i = 0; i < groups.length - 1; i++) {
      final gapStart = groups[i].endTime;
      final gapEnd = groups[i + 1].startTime;

      if (gapEnd.isAfter(gapStart)) {
        gaps.add(TimelineGap(
          startTime: gapStart,
          endTime: gapEnd,
          isQuietSleep: true,
        ));
      }
    }

    // Gap after last group
    if (groups.last.endTime.isBefore(sessionEnd)) {
      gaps.add(TimelineGap(
        startTime: groups.last.endTime,
        endTime: sessionEnd,
        isQuietSleep: true,
      ));
    }

    return gaps;
  }

  /// Returns a human-readable label for an event type.
  String _labelForEventType(String eventType) {
    switch (eventType) {
      case 'snore':
        return 'Snoring Episode';
      case 'gasp_choke':
        return 'Suspected Breathing Disturbance';
      case 'silence_pause':
        return 'Silence/Pause Detected';
      case 'movement_wake':
        return 'Movement/Wake Event';
      case 'breathing_pattern':
        return 'Breathing Pattern';
      default:
        return 'Event';
    }
  }

  /// Filters events by type.
  List<TimelineEvent> filterByType(
    List<TimelineEvent> events,
    String eventType,
  ) {
    return events.where((e) => e.eventType == eventType).toList();
  }

  /// Gets events that have not been marked as false positives.
  List<TimelineEvent> getActiveEvents(List<TimelineEvent> events) {
    return events.where((e) => !e.markedFalsePositive).toList();
  }

  /// Gets summary statistics for a timeline.
  Map<String, dynamic> getTimelineSummary(SessionTimeline timeline) {
    final activeEvents = getActiveEvents(timeline.events);
    final snoreEvents =
        activeEvents.where((e) => e.eventType == 'snore').toList();
    final disturbances = activeEvents
        .where(
            (e) => e.eventType == 'gasp_choke' || e.eventType == 'silence_pause')
        .toList();
    final wakeEvents =
        activeEvents.where((e) => e.eventType == 'movement_wake').toList();

    return {
      'total_events': activeEvents.length,
      'snore_count': snoreEvents.length,
      'snore_total_duration': snoreEvents.fold<Duration>(
          Duration.zero, (sum, e) => sum + e.duration),
      'disturbance_count': disturbances.length,
      'wake_count': wakeEvents.length,
      'quiet_sleep_duration': timeline.gaps
          .where((g) => g.isQuietSleep)
          .fold<Duration>(Duration.zero, (sum, g) => sum + g.duration),
      'session_duration': timeline.totalDuration,
    };
  }
}
