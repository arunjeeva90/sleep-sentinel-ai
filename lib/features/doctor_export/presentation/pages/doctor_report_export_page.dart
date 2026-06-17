import 'package:flutter/material.dart';

/// Doctor report export page for generating and sharing reports.
class DoctorReportExportPage extends StatelessWidget {
  const DoctorReportExportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Report'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.medical_services, size: 64),
            SizedBox(height: 16),
            Text('Doctor Report Export'),
            SizedBox(height: 8),
            Text('Generate a report to share with your healthcare provider.'),
          ],
        ),
      ),
    );
  }
}
