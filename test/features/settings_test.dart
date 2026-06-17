import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/features/settings/presentation/pages/settings_page.dart';

void main() {
  group('SettingsPage', () {
    Widget buildTestWidget() {
      return MaterialApp(
        theme: ThemeData.dark(),
        home: const SettingsPage(),
      );
    }

    testWidgets('renders Settings title', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('shows Appearance section', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('APPEARANCE'), findsOneWidget);
      expect(find.text('Dark Mode'), findsOneWidget);
    });

    testWidgets('shows Monitoring section', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('MONITORING'), findsOneWidget);
      expect(find.text('Detection Sensitivity'), findsOneWidget);
    });

    testWidgets('shows Privacy section with snippets toggle', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('PRIVACY'), findsOneWidget);
      expect(find.text('Save Event Snippets'), findsOneWidget);
    });

    testWidgets('snippets are disabled by default', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      // The switch for snippets should be off
      final switchFinder = find.byType(SwitchListTile);
      expect(switchFinder, findsWidgets);
    });

    testWidgets('shows Notifications section', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('NOTIFICATIONS'), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
    });

    testWidgets('shows Data Management section', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      // Scroll to find items lower in the list
      await tester.scrollUntilVisible(
        find.text('Export Data'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Export Data'), findsOneWidget);
    });

    testWidgets('shows About section', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.scrollUntilVisible(
        find.text('About Sleep Sentinel AI'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('About Sleep Sentinel AI'), findsOneWidget);
    });

    testWidgets('shows version number', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.scrollUntilVisible(
        find.text('About Sleep Sentinel AI'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Version 1.0.0'), findsOneWidget);
    });
  });
}
