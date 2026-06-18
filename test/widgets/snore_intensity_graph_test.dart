import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sentinel_ai/widgets/snore_intensity_graph.dart';

void main() {
  group('SnoreIntensityGraph', () {
    Widget buildTestWidget({
      List<double> intensities = const [0.2, 0.4, 0.6, 0.3, 0.5],
      List<String>? labels,
      bool showAsLine = true,
      Brightness brightness = Brightness.dark,
    }) {
      return MaterialApp(
        theme: brightness == Brightness.dark
            ? ThemeData.dark()
            : ThemeData.light(),
        home: Scaffold(
          body: SnoreIntensityGraph(
            intensities: intensities,
            labels: labels,
            showAsLine: showAsLine,
          ),
        ),
      );
    }

    testWidgets('renders line chart by default', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      // The widget should render without errors
      expect(find.byType(SnoreIntensityGraph), findsOneWidget);
    });

    testWidgets('renders bar chart when showAsLine is false', (tester) async {
      await tester.pumpWidget(buildTestWidget(showAsLine: false));
      expect(find.byType(SnoreIntensityGraph), findsOneWidget);
    });

    testWidgets('renders with labels', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        labels: ['12AM', '1AM', '2AM', '3AM', '4AM'],
      ));
      expect(find.byType(SnoreIntensityGraph), findsOneWidget);
    });

    testWidgets('renders with empty data', (tester) async {
      await tester.pumpWidget(buildTestWidget(intensities: []));
      expect(find.byType(SnoreIntensityGraph), findsOneWidget);
    });

    testWidgets('renders in light theme', (tester) async {
      await tester.pumpWidget(buildTestWidget(brightness: Brightness.light));
      expect(find.byType(SnoreIntensityGraph), findsOneWidget);
    });

    testWidgets('renders with single data point', (tester) async {
      await tester.pumpWidget(buildTestWidget(intensities: [0.5]));
      expect(find.byType(SnoreIntensityGraph), findsOneWidget);
    });

    testWidgets('renders with many data points', (tester) async {
      final intensities = List<double>.generate(20, (i) => i / 20);
      await tester.pumpWidget(buildTestWidget(intensities: intensities));
      expect(find.byType(SnoreIntensityGraph), findsOneWidget);
    });
  });
}
