import 'package:ultralytics_yolo/widgets/yolo_controller.dart';

class YoloManager {
  static final YoloManager _instance = YoloManager._internal();
  factory YoloManager() => _instance;
  YoloManager._internal();

  final YOLOViewController controller = YOLOViewController();

  bool initialized = false;
}
