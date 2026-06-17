import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/features/sleep_report/presentation/pages/sleep_report_page.dart';

void main() {
  group('SleepReportPage', () {
    Widget buildTestWidget() {
      return MaterialApp(
        theme: ThemeData.dark(),
        home: const SleepReportPage(),
      );
    }

    testWidgets('renders Sleep Report title', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Sleep Report'), findsOneWidget);
    });

    testWidgets('shows date header', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('January 15, 2024'), findsOneWidget);
    });

    testWidgets('shows Sleep Timeline section', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Sleep Timeline'), findsOneWidget);
    });

    testWidgets('shows Event Summary section', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Event Summary'), findsOneWidget);
    });

    testWidgets('shows event categories', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Snoring Episodes'), findsOneWidget);
      expect(find.text('Breathing Disturbances'), findsOneWidget);
      expect(find.text('Wake Events'), findsOneWidget);
      expect(find.text('Movements'), findsOneWidget);
    });

    testWidgets('shows Risk Assessment section', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Risk Assessment'), findsOneWidget);
    });

    testWidgets('shows medical disclaimer', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      // Look for part of the disclaimer text
      expect(
        find.textContaining('screening tool'),
        findsOneWidget,
      );
    });

    testWidgets('shows Recommendations section', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Recommendations'), findsOneWidget);
    });
  });
}
