import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/widgets/sleep_timeline_chart.dart';

void main() {
  group('SleepTimelineChart', () {
    Widget buildTestWidget({
      List<TimelineSegment> segments = const [],
      Brightness brightness = Brightness.dark,
    }) {
      return MaterialApp(
        theme: brightness == Brightness.dark
            ? ThemeData.dark()
            : ThemeData.light(),
        home: Scaffold(
          body: SleepTimelineChart(segments: segments),
        ),
      );
    }

    testWidgets('renders with segments', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        segments: const [
          TimelineSegment(startHour: 0, endHour: 1, type: 'light_sleep'),
          TimelineSegment(startHour: 1, endHour: 2, type: 'deep_sleep'),
          TimelineSegment(startHour: 2, endHour: 3, type: 'rem'),
          TimelineSegment(startHour: 3, endHour: 3.5, type: 'wake'),
        ],
      ));

      expect(find.byType(SleepTimelineChart), findsOneWidget);
    });

    testWidgets('renders with empty segments', (tester) async {
      await tester.pumpWidget(buildTestWidget(segments: const []));
      expect(find.byType(SleepTimelineChart), findsOneWidget);
    });

    testWidgets('renders in light theme', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        segments: const [
          TimelineSegment(startHour: 0, endHour: 2, type: 'deep_sleep'),
        ],
        brightness: Brightness.light,
      ));
      expect(find.byType(SleepTimelineChart), findsOneWidget);
    });

    testWidgets('renders with event type segments', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        segments: const [
          TimelineSegment(startHour: 0, endHour: 1, type: 'light_sleep'),
          TimelineSegment(
              startHour: 1, endHour: 1.2, type: 'event', label: 'snore'),
          TimelineSegment(startHour: 1.2, endHour: 3, type: 'deep_sleep'),
        ],
      ));
      expect(find.byType(SleepTimelineChart), findsOneWidget);
    });

    testWidgets('renders full night timeline', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        segments: const [
          TimelineSegment(startHour: 0, endHour: 0.5, type: 'light_sleep'),
          TimelineSegment(startHour: 0.5, endHour: 1.5, type: 'deep_sleep'),
          TimelineSegment(startHour: 1.5, endHour: 2, type: 'rem'),
          TimelineSegment(startHour: 2, endHour: 2.5, type: 'light_sleep'),
          TimelineSegment(startHour: 2.5, endHour: 3, type: 'wake'),
          TimelineSegment(startHour: 3, endHour: 4, type: 'deep_sleep'),
          TimelineSegment(startHour: 4, endHour: 5, type: 'rem'),
          TimelineSegment(startHour: 5, endHour: 7, type: 'light_sleep'),
        ],
      ));
      expect(find.byType(SleepTimelineChart), findsOneWidget);
    });
  });

  group('TimelineSegment', () {
    test('creates with required fields', () {
      const segment = TimelineSegment(
        startHour: 0,
        endHour: 1.5,
        type: 'deep_sleep',
      );

      expect(segment.startHour, equals(0));
      expect(segment.endHour, equals(1.5));
      expect(segment.type, equals('deep_sleep'));
      expect(segment.label, isNull);
    });

    test('creates with optional label', () {
      const segment = TimelineSegment(
        startHour: 2,
        endHour: 2.5,
        type: 'event',
        label: 'Snore detected',
      );

      expect(segment.label, equals('Snore detected'));
    });
  });
}
