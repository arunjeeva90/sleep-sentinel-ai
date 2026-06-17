import 'package:flutter/material.dart';

/// Trends page showing sleep quality and event trends over time.
class TrendsPage extends StatelessWidget {
  const TrendsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trends'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.trending_up, size: 64),
            SizedBox(height: 16),
            Text('Sleep Trends'),
            SizedBox(height: 8),
            Text('Track your sleep quality over time.'),
          ],
        ),
      ),
    );
  }
}
