import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:krop/yolo_manager.dart';
import 'package:krop/yolo_monitoring.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ultralytics_yolo/ultralytics_yolo.dart';


class LiveDetectionScreen extends StatefulWidget {
  const LiveDetectionScreen({super.key});

  @override
  State<LiveDetectionScreen> createState() => _LiveDetectionScreenState();
}

class _LiveDetectionScreenState extends State<LiveDetectionScreen> {

  // 1. Add this flag to the top of your class variables
  //bool _isReporting = false;

// 2. Create the handler function
  Future<void> _handleDiseaseDetection(String diseaseName) async {
    debugPrint('Attempting to report: $diseaseName');
    if (_isReporting) return; // Guard: Don't start another report if one is in progress

    setState(() => _isReporting = true);

    try {
      // A. Get the GPS Coordinates
      debugPrint('Step 1: Checking GPS...');
      Position position = await Geolocator.getCurrentPosition(
          locationSettings: LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: const Duration(seconds: 5),
          )
      );

      // B. Push to Supabase
      debugPrint('Step 2: Sending to Supabase...');
      await Supabase.instance.client.from('yolo').insert({
        'disease_name': diseaseName,
        'lat': position.latitude,
        'lng': position.longitude,
        //'created_at': DateTime.now().toIso8601String(),
      });

      // C. Show the Notification (We'll set the setup for this next)
      debugPrint('Successfully reported $diseaseName at ${position.latitude}');

    } catch (e) {
      debugPrint('Error reporting detection: $e');
    } finally {
      // Allow the next report after 30 seconds (or your chosen cooldown)
      Future.delayed(const Duration(seconds: 30), () {
        setState(() => _isReporting = false);
      });
    }
  }

  final YoloManager _yoloManager = YoloManager();

  bool _isReporting = false;
  bool isFrontCamera = false;

  late bool isModelLoaded;

  @override
  void initState() {
    super.initState();
    isModelLoaded = _yoloManager.initialized;
  }


  void toggleCamera() async {
    await _yoloManager.controller.switchCamera();
    setState( () {
      isFrontCamera = !isFrontCamera;
    });
  }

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

      body: Stack(
        fit: StackFit.expand,
        children: [
          YOLOView(
            controller: _yoloManager.controller,
            modelPath: 'best_float32', // ← must match your asset name (no .tflite)
            task: YOLOTask.detect,
            useGpu: false,
            confidenceThreshold: 0.467,
            iouThreshold: 0.8,
            showOverlays: true,
            lensFacing: LensFacing.back,
            cameraResolution: '1080p',
            onResult: (List<YOLOResult> results) { // The result
              if (!isModelLoaded && results.isNotEmpty) {
                setState(() => isModelLoaded = true);
                _yoloManager.initialized = true;
              }
              for (final r in results) {

                if (!_isReporting) {
                  _handleDiseaseDetection(r.className);
                }
                debugPrint(
                  '${r.className.padRight(12)} '
                      '${(r.confidence * 100).toStringAsFixed(1)}% '
                      '@ ${r.boundingBox}',
                );
              }
            },
            onPerformanceMetrics: (metrics) {
              debugPrint('FPS: ${metrics.fps.toStringAsFixed(1)}');
            },
          ),

          if (!isModelLoaded)
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading model & camera...', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: CupertinoButton.filled(
                color: const Color(0xFF00C853),
                padding: EdgeInsets.zero,
                minimumSize: Size(75,75),
                borderRadius: BorderRadius.circular(12),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const YoloMonitoring()),
                  );
                },
                child:Icon(
                  PhosphorIconsBold.monitor, // This is direct IconData
                  color: Colors.white,
                  size: 48, // Icon Size
                ),

              )
            )
          )
        ],
      ),
    );
  }
}