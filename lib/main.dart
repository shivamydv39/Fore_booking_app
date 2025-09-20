import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import 'app.dart';
import 'controllers/booking_controller.dart';
import 'controllers/settings_controller.dart';
import 'services/booking_service.dart';
import 'services/foreground_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize foreground task communication port
  FlutterForegroundTask.initCommunicationPort();

  // Initialize services and controllers
  await BookingService.init();
  await ForegroundService.init();

  // Initialize GetX controllers
  Get.put(BookingController());
  Get.put(SettingsController());

  runApp(const MyApp());
}
