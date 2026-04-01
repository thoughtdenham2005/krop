import 'package:flutter/material.dart';
import 'package:krop/yolo.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'moisture_monitoring.dart';

Future<void> main() async {
  // LINE 6: Ensure Flutter widgets are bound before running async code
  WidgetsFlutterBinding.ensureInitialized();

  // LINE 9: Initialize connection to Supabase
  // REPLACE these with your actual values from the Supabase Dashboard
  await Supabase.initialize(
    url: 'PRIVATE_URL',
    anonKey: 'PRIVATE_ANON_KEY',
  );

  await Supabase.initialize(
    url: 'PRIVATE_URL',
    anonKey: 'PRIVATE_ANON_KEY',
  );

  runApp(const KropApp());
}

class KropApp extends StatelessWidget {
  const KropApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'sans-serif', // Use a clean font for the ag-tech look
      ),
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Exact green color from your branding
    const kropGreen = Color(0xFF00C853);

    return Scaffold(
      backgroundColor: const Color(0xFFEEEEEE), // Light grey for 3D contrast
      appBar: AppBar(
        backgroundColor: kropGreen,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'krop',
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // 1. Moisture Monitoring Card
            Expanded(
              child: MonitoringCard(
                title: 'Moisture\nMonitoring',
                icon: PhosphorIcons.monitor(),
                color: kropGreen,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SensorDashboard()),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            // 2. Disease Monitoring Card
            Expanded(
              child: MonitoringCard(
                title: 'Disease\nMonitoring',
                icon: PhosphorIcons.leaf(),
                color: kropGreen,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => LiveDetectionScreen())
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MonitoringCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const MonitoringCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            // Dark Shadow for depth
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              offset: const Offset(8, 8),
              blurRadius: 16,
            ),
            // Light Highlight for the "pop" effect
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.15),
              offset: const Offset(-4, -4),
              blurRadius: 12,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
                shadows: [
                  Shadow(
                    offset: const Offset(2, 2),
                    blurRadius: 4,
                    color: Colors.black.withValues(alpha: 0.3),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            // Corrected: Uses the dynamic icon passed from the dashboard
            Icon(
              icon,
              size: 110,
              color: Colors.black.withValues(alpha: 0.8),
            ),
          ],
        ),
      ),
    );
  }
}