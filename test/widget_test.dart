import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sleep_sentinel_ai/app/app.dart';

void main() {
  testWidgets('App builds and shows home dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SleepSentinelApp(),
      ),
    );

    expect(find.text('Sleep Sentinel AI'), findsOneWidget);
    expect(find.text('Ready for tonight?'), findsOneWidget);
  });
}
