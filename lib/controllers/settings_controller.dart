import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import '../services/foreground_service.dart';

class SettingsController extends GetxController {
  static const String kIntervalKey = 'service_interval_seconds';

  final RxInt intervalSeconds = 30.obs;
  final RxBool serviceRunning = false.obs;
  final RxInt tickCount = 0.obs;
  final RxList<String> logs = <String>[].obs;

  late SharedPreferences _prefs;

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();

    // Load saved interval
    intervalSeconds.value = _prefs.getInt(kIntervalKey) ?? 30;

    // Check if service is running
    final running = await _isServiceRunning();
    serviceRunning.value = running;

    // Load tick + logs
    tickCount.value = await ForegroundService.readTick();
    logs.assignAll(await ForegroundService.readLogs());

    // Listen for data sent from TaskHandler
    FlutterForegroundTask.addTaskDataCallback(_onReceiveTaskData);
  }

  /// Proper way to check service running
  Future<bool> _isServiceRunning() async {
    try {
      return await FlutterForegroundTask.isRunningService;
    } catch (_) {
      return false;
    }
  }

  /// Update interval and restart service if running
  Future<void> setIntervalSeconds(int seconds) async {
    intervalSeconds.value = seconds;
    await _prefs.setInt(kIntervalKey, seconds);

    if (serviceRunning.value) {
      await ForegroundService.stopService();
      await ForegroundService.startService(intervalSeconds: seconds);
    }
  }

  Future<void> startService() async {
    await ForegroundService.startService(intervalSeconds: intervalSeconds.value);
    serviceRunning.value = true;

    // Refresh immediately
    await refreshLogs();
  }

  Future<void> stopService() async {
    await ForegroundService.stopService();
    serviceRunning.value = false;
  }

  Future<void> refreshLogs() async {
    logs.assignAll(await ForegroundService.readLogs());
    tickCount.value = await ForegroundService.readTick();
  }

  /// Callback for background → main communication
  void _onReceiveTaskData(Object data) {
    if (data is Map<String, dynamic>) {
      final tick = data['tick'] as int?;
      if (tick != null) {
        tickCount.value = tick;
      }
      logs.insert(0, "Tick from background: $tick");
    }
  }

  @override
  void onClose() {
    FlutterForegroundTask.removeTaskDataCallback(_onReceiveTaskData);
    super.onClose();
  }
}
