import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/features/monitoring/presentation/pages/home_dashboard_page.dart';

void main() {
  group('HomeDashboardPage', () {
    Widget buildTestWidget() {
      return MaterialApp(
        theme: ThemeData.dark(),
        home: const HomeDashboardPage(),
      );
    }

    testWidgets('renders main title', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Sleep Sentinel AI'), findsOneWidget);
    });

    testWidgets('shows quick start card', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Ready for tonight?'), findsOneWidget);
      expect(find.text('Start Monitoring'), findsOneWidget);
    });

    testWidgets('displays last night section', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Last Night'), findsOneWidget);
      expect(find.text('View Report'), findsOneWidget);
    });

    testWidgets('shows risk assessment card', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Risk Assessment'), findsOneWidget);
    });

    testWidgets('shows sleep metric cards', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Sleep Duration'), findsOneWidget);
      expect(find.text('Snore Events'), findsOneWidget);
      expect(find.text('Disturbances'), findsOneWidget);
      expect(find.text('Efficiency'), findsOneWidget);
    });

    testWidgets('shows weekly trend section', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Weekly Trend'), findsOneWidget);
      expect(find.text('See All'), findsOneWidget);
    });

    testWidgets('shows quick actions', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.text('Calibrate Room'), findsOneWidget);
      expect(find.text('Morning Check-in'), findsOneWidget);
      expect(find.text('Doctor Report'), findsOneWidget);
    });

    testWidgets('shows sleep tip', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Sleep Tip'), findsOneWidget);
    });

    testWidgets('settings icon is accessible', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.byIcon(Icons.settings), findsOneWidget);
    });
  });
}
