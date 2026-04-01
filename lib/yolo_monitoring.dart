import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'lovable_browser.dart';

class YoloMonitoring extends StatefulWidget {
  const YoloMonitoring({super.key});

  @override
  State<YoloMonitoring> createState() => _YoloMonitoringState();
}

class _YoloMonitoringState extends State<YoloMonitoring> {

  final _yoloStream = Supabase.instance.client
      .from('yolo')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: true);


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF00C853),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Disease Monitoring',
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
        stream: _yoloStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final logs = snapshot.data!; //you tell dart that eventhough the data looks empty, you promise that there will be a value for this particular variable


          return Stack(
            children: [
              ListView.builder(
                padding: const EdgeInsets.only(bottom:100),
                itemCount: logs.length,
                itemBuilder: (context, index) {
                  final row = logs[index];

                  final DateTime utcTime = DateTime.parse(row['created_at']);
                  final DateTime localTime = utcTime.toLocal();

                  final String formattedTime = DateFormat('hh:mm a').format(localTime);

                  return Card(
                      elevation: 2,
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.white,
                            child: Icon(Icons.sensors, color: Colors.black),
                          ),
                          title: Text('Disease: ${row['disease_name']}'),
                        trailing: Text(
                          formattedTime,
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        )
                      )
                  );
                }
              ),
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

      )
    );
  }

}


