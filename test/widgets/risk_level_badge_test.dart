import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/widgets/risk_level_badge.dart';

void main() {
  group('RiskLevelBadge', () {
    Widget buildTestWidget({
      required String riskLevel,
      bool showIcon = true,
      Brightness brightness = Brightness.dark,
    }) {
      return MaterialApp(
        theme: brightness == Brightness.dark
            ? ThemeData.dark()
            : ThemeData.light(),
        home: Scaffold(
          body: RiskLevelBadge(
            riskLevel: riskLevel,
            showIcon: showIcon,
          ),
        ),
      );
    }

    testWidgets('displays Low Risk text', (tester) async {
      await tester.pumpWidget(buildTestWidget(riskLevel: 'low'));
      expect(find.text('Low Risk'), findsOneWidget);
    });

    testWidgets('displays Moderate Risk text', (tester) async {
      await tester.pumpWidget(buildTestWidget(riskLevel: 'moderate'));
      expect(find.text('Moderate Risk'), findsOneWidget);
    });

    testWidgets('displays High Risk text', (tester) async {
      await tester.pumpWidget(buildTestWidget(riskLevel: 'high'));
      expect(find.text('High Risk'), findsOneWidget);
    });

    testWidgets('shows check icon for low risk', (tester) async {
      await tester.pumpWidget(buildTestWidget(riskLevel: 'low'));
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    });

    testWidgets('shows warning icon for moderate risk', (tester) async {
      await tester.pumpWidget(buildTestWidget(riskLevel: 'moderate'));
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });

    testWidgets('shows error icon for high risk', (tester) async {
      await tester.pumpWidget(buildTestWidget(riskLevel: 'high'));
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('hides icon when showIcon is false', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        riskLevel: 'low',
        showIcon: false,
      ));
      expect(find.byIcon(Icons.check_circle_outline), findsNothing);
      expect(find.text('Low Risk'), findsOneWidget);
    });

    testWidgets('renders in light theme', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        riskLevel: 'moderate',
        brightness: Brightness.light,
      ));
      expect(find.text('Moderate Risk'), findsOneWidget);
    });

    testWidgets('handles unknown risk level gracefully', (tester) async {
      await tester.pumpWidget(buildTestWidget(riskLevel: 'unknown'));
      expect(find.text('Unknown'), findsOneWidget);
    });
  });
}
