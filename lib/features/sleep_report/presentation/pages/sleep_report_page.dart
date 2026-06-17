import 'package:flutter/material.dart';

/// Nightly sleep report page showing detailed analysis results.
class SleepReportPage extends StatelessWidget {
  const SleepReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep Report'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assessment, size: 64),
            SizedBox(height: 16),
            Text('Sleep Report'),
            SizedBox(height: 8),
            Text('Detailed analysis of your night.'),
          ],
        ),
      ),
    );
  }
}
