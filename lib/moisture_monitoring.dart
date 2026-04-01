// LINE 1: Import necessary packages
import 'package:flutter/material.dart';
import 'package:krop/lovable_browser.dart';
//import 'package:krop/sensor_history_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SensorDashboard extends StatefulWidget {
  const SensorDashboard({super.key});

  @override
  State<SensorDashboard> createState() => _SensorDashboardState();
}

class _SensorDashboardState extends State<SensorDashboard> {
  // Define the stream specifically for your IotSensor table
  // We sort by created_at to ensure the newest reading is at the top
  final _sensorStream = Supabase.instance.client
      .from('IotSensor')
      .stream(primaryKey: ['id'])
      .order('moisture', ascending: true);

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'healthy': return Colors.green;
      case 'warning': return Colors.orange;
      case 'critical': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF00C853),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Moisture Monitoring',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.bold,
          )
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        )
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _sensorStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final logs = snapshot.data!;

          // Prepare Markers for the map

          return Stack(
              children: [
                // THE LIST VIEW
                ListView.builder(
                    padding: const EdgeInsets.only(bottom:100),
                    itemCount: logs.length, //counts how many sensors in supabase
                    itemBuilder: (context, index) {
                      final row = logs[index];
                      final status = row['status'].toString().toLowerCase();
                      final statusColor = _getStatusColor(status);

                      return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: statusColor.withValues(alpha: 0.1),
                                child: Icon(status == "healthy" ? Icons.eco : Icons.sensors, color: statusColor),
                              ),
                              title: Text('Sensor: ${row['sensor_id']}'),
                              subtitle: Text("Moisture Level: ${row['moisture']}%"),
                              trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(status.toUpperCase(), style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
                                    Text(row['created_at'].toString().substring(11, 16), style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                  ]
                              )
                          )
                      );
                    }
                ),
                // THE MINI MAP
                Positioned(
                  bottom: 20,
                  right: 20,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LovableWebView()),
                      );
                    }, child: const Text('FULL MAP'),

                  ),
                ),
              ]
          );
        },
      ),
    );
  }
}

