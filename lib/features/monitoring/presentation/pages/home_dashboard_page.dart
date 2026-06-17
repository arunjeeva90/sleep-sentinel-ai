import 'package:flutter/material.dart';

/// Main home dashboard showing sleep summary and quick actions.
class HomeDashboardPage extends StatelessWidget {
  const HomeDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep Sentinel AI'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.dashboard, size: 64),
            SizedBox(height: 16),
            Text('Home Dashboard'),
            SizedBox(height: 8),
            Text('Your sleep overview and quick actions.'),
          ],
        ),
      ),
    );
  }
}
