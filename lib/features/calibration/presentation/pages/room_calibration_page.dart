import 'package:flutter/material.dart';

/// Room calibration page for ambient noise baseline setup.
class RoomCalibrationPage extends StatelessWidget {
  const RoomCalibrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Room Calibration'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.tune, size: 64),
            SizedBox(height: 16),
            Text('Room Calibration'),
            SizedBox(height: 8),
            Text('Calibrate microphone for your room environment.'),
          ],
        ),
      ),
    );
  }
}
