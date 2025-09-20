import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/settings_controller.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'dart:io' show Platform;

class SettingsPage extends StatefulWidget {
  SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> with TickerProviderStateMixin {
  final SettingsController ctrl = Get.find();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _requestPermissions();
   
  }

    Future<void> _requestPermissions() async {
    // Notification permission (Android 13+ and iOS if you need notification)
    final status = await FlutterForegroundTask.checkNotificationPermission();
    if (status != NotificationPermission.granted) {
      await FlutterForegroundTask.requestNotificationPermission();
    }

    if (Platform.isAndroid) {
      // Battery optimization ignore (so foreground service keeps running)
      if (!await FlutterForegroundTask.isIgnoringBatteryOptimizations) {
        await FlutterForegroundTask.requestIgnoreBatteryOptimization();
      }

      // Optional: exact alarms permission (rarely needed, only if you use alarms)
      // if (!await FlutterForegroundTask.canScheduleExactAlarms) {
      //   await FlutterForegroundTask.openAlarmsAndRemindersSettings();
      // }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Settings & Service'),
        elevation: 0,
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.settings), text: 'Service Control'),
            Tab(icon: Icon(Icons.list_alt), text: 'Service Logs'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildServiceControlTab(),
          _buildServiceLogsTab(),
        ],
      ),
    );
  }

  Widget _buildServiceControlTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Obx(() {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service Status Card
            _buildServiceStatusCard(),
            
            const SizedBox(height: 20),
            
            // Service Interval Configuration
            _buildIntervalConfigCard(),
            
            const SizedBox(height: 20),
            
            // Service Controls
            _buildServiceControlsCard(),
            
            const SizedBox(height: 20),
            
            // Service Statistics
            _buildServiceStatsCard(),
          ],
        );
      }),
    );
  }

  Widget _buildServiceLogsTab() {
    return Column(
      children: [
        // Logs Header with Refresh Button
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(Icons.analytics, color: Colors.blue[600]),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Service Logs',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Real-time service activity',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Obx(() => Text(
                'Ticks: ${ctrl.tickCount.value}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[600],
                ),
              )),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () async {
                  await ctrl.refreshLogs();
                  _showSnackbar('Logs refreshed', 'Tick count updated', Colors.green);
                },
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Refresh'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[600],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Logs List
        Expanded(
          child: Obx(() {
            if (ctrl.logs.isEmpty) {
              return _buildEmptyLogsState();
            }
            
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: ctrl.logs.length,
              itemBuilder: (context, index) {
                final log = ctrl.logs[index];
                final isRecent = index < 3; // Highlight recent logs
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isRecent ? Colors.blue[50] : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isRecent ? Colors.blue[200]! : Colors.grey[200]!,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isRecent ? Colors.green : Colors.grey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          log,
                          style: TextStyle(
                            fontSize: 13,
                            fontFamily: 'monospace',
                            color: isRecent ? Colors.blue[800] : Colors.grey[700],
                            fontWeight: isRecent ? FontWeight.w500 : FontWeight.normal,
                          ),
                        ),
                      ),
                      if (isRecent)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue[600],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'NEW',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  

  Widget _buildServiceStatusCard() {
    return Obx(() {
      final isRunning = ctrl.serviceRunning.value;
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: isRunning
                  ? [Colors.green[400]!, Colors.green[600]!]
                  : [Colors.grey[400]!, Colors.grey[600]!],
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isRunning ? Icons.play_circle_filled : Icons.pause_circle_filled,
                  color: isRunning ? Colors.green : Colors.grey,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Service Status',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      isRunning ? 'RUNNING' : 'STOPPED',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isRunning,
                onChanged: (v) async {
                  if (v) {
                    await ctrl.startService();
                    _showSnackbar('Service Started', 'Background service is now running', Colors.green);
                  } else {
                    await ctrl.stopService();
                    _showSnackbar('Service Stopped', 'Background service has been stopped', Colors.red);
                  }
                },
                activeColor: Colors.white,
                activeTrackColor: Colors.white.withOpacity(0.3),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildIntervalConfigCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.timer, color: Colors.blue[600]),
                const SizedBox(width: 8),
                const Text(
                  'Service Interval',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Configure how often the service performs tasks',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            Obx(() => Row(
              children: [
                Expanded(
                  child: _buildIntervalChip(
                    label: '30 seconds',
                    value: 30,
                    icon: Icons.speed,
                    description: 'Fast',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildIntervalChip(
                    label: '60 seconds',
                    value: 60,
                    icon: Icons.schedule,
                    description: 'Standard',
                  ),
                ),
              ],
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildIntervalChip({
    required String label,
    required int value,
    required IconData icon,
    required String description,
  }) {
    final isSelected = ctrl.intervalSeconds.value == value;
    
    return GestureDetector(
      onTap: () => ctrl.setIntervalSeconds(value),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue[50] : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.blue[300]! : Colors.grey[300]!,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.blue[600] : Colors.grey[600],
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.blue[600] : Colors.grey[600],
              ),
            ),
            Text(
              description,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.blue[500] : Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceControlsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.control_camera, color: Colors.blue[600]),
                const SizedBox(width: 8),
                const Text(
                  'Service Controls',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Obx(() => Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: ctrl.serviceRunning.value 
                        ? null 
                        : () async {
                            await ctrl.startService();
                            _showSnackbar('Started', 'Service is now running', Colors.green);
                          },
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start Service'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: ctrl.serviceRunning.value 
                        ? () async {
                            await ctrl.stopService();
                            _showSnackbar('Stopped', 'Service has been stopped', Colors.red);
                          }
                        : null,
                    icon: const Icon(Icons.stop),
                    label: const Text('Stop Service'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceStatsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: Colors.blue[600]),
                const SizedBox(width: 8),
                const Text(
                  'Service Statistics',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Total Ticks',
                    ctrl.tickCount.value.toString(),
                    Icons.timer,
                    Colors.blue,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Interval',
                    '${ctrl.intervalSeconds.value}s',
                    Icons.schedule,
                    Colors.orange,
                  ),
                ),
                Expanded(
                  child: Obx(() => _buildStatItem(
                    'Status',
                    ctrl.serviceRunning.value ? 'Active' : 'Inactive',
                    ctrl.serviceRunning.value ? Icons.check_circle : Icons.pause_circle,
                    ctrl.serviceRunning.value ? Colors.green : Colors.grey,
                  )),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyLogsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.list_alt,
              size: 40,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No logs yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start the service to see logs appear here',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackbar(String title, String message, Color color) {
    Get.snackbar(
      title,
      message,
      backgroundColor: color,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      duration: const Duration(seconds: 2),
    );
  }
}