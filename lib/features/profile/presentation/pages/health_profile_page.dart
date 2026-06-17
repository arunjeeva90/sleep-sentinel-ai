import 'package:flutter/material.dart';

/// Health profile setup and editing page.
class HealthProfilePage extends StatelessWidget {
  const HealthProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Profile'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person, size: 64),
            SizedBox(height: 16),
            Text('Health Profile Setup'),
            SizedBox(height: 8),
            Text('Provide health context for better screening.'),
          ],
        ),
      ),
    );
  }
}
