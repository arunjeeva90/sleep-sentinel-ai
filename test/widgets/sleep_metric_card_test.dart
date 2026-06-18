import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/widgets/sleep_metric_card.dart';

void main() {
  group('SleepMetricCard', () {
    Widget buildTestWidget({
      IconData icon = Icons.access_time,
      String value = '7h 30m',
      String label = 'Sleep Duration',
      double? trendValue,
      Brightness brightness = Brightness.dark,
    }) {
      return MaterialApp(
        theme: brightness == Brightness.dark
            ? ThemeData.dark()
            : ThemeData.light(),
        home: Scaffold(
          body: SleepMetricCard(
            icon: icon,
            value: value,
            label: label,
            trendValue: trendValue,
          ),
        ),
      );
    }

    testWidgets('displays value and label', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('7h 30m'), findsOneWidget);
      expect(find.text('Sleep Duration'), findsOneWidget);
    });

    testWidgets('displays icon', (tester) async {
      await tester.pumpWidget(buildTestWidget(icon: Icons.hotel));

      expect(find.byIcon(Icons.hotel), findsOneWidget);
    });

    testWidgets('shows trend indicator when trendValue is provided',
        (tester) async {
      await tester.pumpWidget(buildTestWidget(trendValue: 0.05));

      expect(find.byIcon(Icons.trending_up), findsOneWidget);
      expect(find.text('+5%'), findsOneWidget);
    });

    testWidgets('shows negative trend correctly', (tester) async {
      await tester.pumpWidget(buildTestWidget(trendValue: -0.1));

      expect(find.byIcon(Icons.trending_down), findsOneWidget);
      expect(find.text('-10%'), findsOneWidget);
    });

    testWidgets('hides trend indicator when trendValue is null',
        (tester) async {
      await tester.pumpWidget(buildTestWidget(trendValue: null));

      expect(find.byIcon(Icons.trending_up), findsNothing);
      expect(find.byIcon(Icons.trending_down), findsNothing);
    });

    testWidgets('renders in light theme', (tester) async {
      await tester.pumpWidget(
          buildTestWidget(brightness: Brightness.light));

      expect(find.text('7h 30m'), findsOneWidget);
      expect(find.text('Sleep Duration'), findsOneWidget);
    });

    testWidgets('renders in dark theme', (tester) async {
      await tester
          .pumpWidget(buildTestWidget(brightness: Brightness.dark));

      expect(find.text('7h 30m'), findsOneWidget);
      expect(find.text('Sleep Duration'), findsOneWidget);
    });
  });
}
