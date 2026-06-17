import 'package:flutter/material.dart';

/// Event details page for inspecting a specific sleep event.
class EventDetailsPage extends StatelessWidget {
  const EventDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline, size: 64),
            SizedBox(height: 16),
            Text('Event Details'),
            SizedBox(height: 8),
            Text('Detailed view of a detected sleep event.'),
          ],
        ),
      ),
    );
  }
}
