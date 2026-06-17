import 'package:flutter/material.dart';

/// Active sleep monitoring page shown during a recording session.
class MonitoringPage extends StatelessWidget {
  const MonitoringPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep Monitoring'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.mic, size: 64),
            SizedBox(height: 16),
            Text('Sleep Monitoring Active'),
            SizedBox(height: 8),
            Text('Listening for sleep events...'),
          ],
        ),
      ),
    );
  }
}
