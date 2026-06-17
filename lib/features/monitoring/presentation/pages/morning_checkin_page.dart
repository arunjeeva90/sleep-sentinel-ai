import 'package:flutter/material.dart';

/// Morning check-in page for subjective sleep quality input.
class MorningCheckinPage extends StatelessWidget {
  const MorningCheckinPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Morning Check-in'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wb_sunny, size: 64),
            SizedBox(height: 16),
            Text('Morning Check-in'),
            SizedBox(height: 8),
            Text('How did you sleep last night?'),
          ],
        ),
      ),
    );
  }
}
