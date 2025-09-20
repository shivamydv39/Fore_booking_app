import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../controllers/settings_controller.dart';

/// ---------- TOP-LEVEL ENTRYPOINT REQUIRED BY PLUGIN ----------
@pragma('vm:entry-point')
void startCallback() {
  // This is executed in the background isolate. Register the TaskHandler here.
  FlutterForegroundTask.setTaskHandler(MyTaskHandler());
}

/// ---------- ForegroundService wrapper ----------
class ForegroundService {
  static const _prefsTickKey = 'foreground_tick_count';
  static const _prefsLogKey = 'foreground_tick_logs';
  static SharedPreferences? _prefs;
  static const int logLimit = 50;

  /// Initialize plugin options.
  /// If you want two-way communication add `FlutterForegroundTask.initCommunicationPort()` in `main()` before runApp().
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'foreground_booking_channel',
        channelName: 'Booking Foreground Service',
        channelDescription: 'Notification channel for foreground task',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(30000), // 30s default
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  /// Start the foreground service. `serviceTypes` is supported by startService.
  static Future<void> startService({int intervalSeconds = 30}) async {
    final int intervalMs = intervalSeconds * 1000;

    try {
      if (!(await FlutterForegroundTask.isRunningService)) {
        await FlutterForegroundTask.startService(
          serviceId: 256,
          notificationTitle: 'Foreground Booking Service',
          notificationText: 'Running periodic tasks every $intervalSeconds seconds',
          notificationButtons: [
            const NotificationButton(id: 'btn_stop', text: 'Stop'),
          ],
          // specify a safe service type that does not need location permission
          serviceTypes: [
            ForegroundServiceTypes.dataSync,
          ],
          // pass top-level callback
          callback: startCallback,
        );
        developer.log('Foreground service started', name: 'ForegroundService');
      } else {
        await FlutterForegroundTask.updateService(
          notificationTitle: 'Foreground Booking Service',
          notificationText: 'Running periodic tasks every $intervalSeconds seconds',
        );
        developer.log('Foreground service updated (already running)', name: 'ForegroundService');
      }

      // save interval in prefs
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(SettingsController.kIntervalKey, intervalSeconds);

      // update task options (interval)
      await FlutterForegroundTask.updateService(
        foregroundTaskOptions: ForegroundTaskOptions(
          eventAction: ForegroundTaskEventAction.repeat(intervalMs),
          autoRunOnBoot: false,
          allowWakeLock: true,
          allowWifiLock: true,
        ),
      );
    } catch (e, st) {
      developer.log('Failed to start/update service: $e\n$st', name: 'ForegroundService', level: 1000);
    }
  }

  /// Stop the foreground service.
  static Future<void> stopService() async {
    try {
      if (await FlutterForegroundTask.isRunningService) {
        await FlutterForegroundTask.stopService();
        developer.log('Foreground service stopped', name: 'ForegroundService');
      } else {
        developer.log('Foreground service not running', name: 'ForegroundService');
      }
    } catch (e, st) {
      developer.log('Failed to stop service: $e\n$st', name: 'ForegroundService', level: 1000);
    }
  }

  static Future<int> incrementTick() async {
    _prefs ??= await SharedPreferences.getInstance();
    final current = _prefs!.getInt(_prefsTickKey) ?? 0;
    final next = current + 1;
    await _prefs!.setInt(_prefsTickKey, next);

    final logs = _prefs!.getStringList(_prefsLogKey) ?? [];
    final entry = '${DateTime.now().toIso8601String()} - tick:$next';
    logs.insert(0, entry);
    if (logs.length > logLimit) logs.removeRange(logLimit, logs.length);
    await _prefs!.setStringList(_prefsLogKey, logs);

    developer.log('ForegroundTick: $next', name: 'ForegroundService');
    return next;
  }

  static Future<int> readTick() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!.getInt(_prefsTickKey) ?? 0;
  }

  static Future<List<String>> readLogs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!.getStringList(_prefsLogKey) ?? [];
  }
}

/// ---------- Task handler (v9+ API) ----------
class MyTaskHandler extends TaskHandler {
  int _count = 0;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    final prefs = await SharedPreferences.getInstance();
    final interval = prefs.getInt(SettingsController.kIntervalKey) ?? 30;
    developer.log("Task started with interval: $interval", name: "TaskHandler");
    await ForegroundService.incrementTick();
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    _count++;
    developer.log("onRepeatEvent #$_count", name: "TaskHandler");
    ForegroundService.incrementTick();

    FlutterForegroundTask.updateService(
      notificationText: "Tick: $_count at $timestamp",
    );

    FlutterForegroundTask.sendDataToMain({
      "tick": _count,
      "timestamp": timestamp.toIso8601String(),
    });
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    developer.log("Task destroyed (timeout=$isTimeout)", name: "TaskHandler");
  }

  @override
  void onNotificationButtonPressed(String id) {
    if (id == 'btn_stop') {
      FlutterForegroundTask.stopService();
    }
  }

  @override
  void onNotificationPressed() {
    FlutterForegroundTask.launchApp();
  }

  @override
  void onNotificationDismissed() {
    developer.log("Notification dismissed", name: "TaskHandler");
  }

  @override
  void onReceiveData(Object data) {
    developer.log("Received from main: $data", name: "TaskHandler");
  }
}
