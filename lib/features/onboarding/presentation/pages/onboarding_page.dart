import 'package:flutter/material.dart';

/// Onboarding screen shown to new users.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.nightlight_round, size: 80),
            SizedBox(height: 24),
            Text(
              'Sleep Sentinel AI',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('AI-powered sleep screening'),
          ],
        ),
      ),
    );
  }
}
