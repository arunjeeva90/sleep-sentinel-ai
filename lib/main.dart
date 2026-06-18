import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // TODO: Initialize database
  // TODO: Initialize notification service
  // TODO: Load app settings

  runApp(
    const ProviderScope(
      child: SleepSentinelApp(),
    ),
  );
}
