import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import 'package:vibration/vibration.dart';
import '../models/medicine.dart';
import '../services/database_service.dart';
import '../services/pharmacy_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String _medicationChannelId = 'medication_reminders';
  static const String _medicationChannelName = 'Medication Reminders';
  static const String _medicationChannelDescription =
      'Notifications for medication reminders';

  static const String _alarmChannelId = 'medication_alarms';
  static const String _alarmChannelName = 'Medication Alarms';
  static const String _alarmChannelDescription =
      'Full-screen alarms for medication reminders';

  Future<void> initialize() async {
    try {
      // Initialize timezone
      tz.initializeTimeZones();

      // Initialize Android settings
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      // Initialize iOS settings
      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );

      // Initialize settings
      const InitializationSettings initializationSettings =
          InitializationSettings(
            android: initializationSettingsAndroid,
            iOS: initializationSettingsIOS,
          );

      // Initialize the plugin
      await _flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Create notification channels
      await _createNotificationChannel();

      // Request permissions
      await _requestPermissions();
    } catch (e) {
      debugPrint('NotificationService initialization error: $e');
      // Continue even if notification initialization fails
    }
  }

  Future<void> _createNotificationChannel() async {
    // Regular medication notification channel
    const AndroidNotificationChannel androidNotificationChannel =
        AndroidNotificationChannel(
          _medicationChannelId,
          _medicationChannelName,
          description: _medicationChannelDescription,
          importance: Importance.high,
          enableVibration: true,
          playSound: true,
        );

    // Alarm notification channel for full-screen alarms
    const AndroidNotificationChannel alarmNotificationChannel =
        AndroidNotificationChannel(
          'medication_alarms',
          'Medication Alarms',
          description: 'Full-screen medication alarms',
          importance: Importance.max,
          enableVibration: true,
          playSound: true,
          showBadge: false,
        );

    final androidPlugin = _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.createNotificationChannel(androidNotificationChannel);
    await androidPlugin?.createNotificationChannel(alarmNotificationChannel);
  }

  Future<void> _requestPermissions() async {
    // Request notification permissions
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    // Request Android permissions
    await Permission.notification.request();
    await Permission.scheduleExactAlarm.request();
    await Permission.ignoreBatteryOptimizations.request();
  }

  Future<void> scheduleMedicineReminder(
    Medicine medicine,
    DateTime scheduledTime, {
    int attempt = 1,
  }) async {
    final scheduledTZTime = tz.TZDateTime.from(scheduledTime, tz.local);

    // Schedule only ONE notification to prevent looping
    await scheduleNotification(
      id: _generateNotificationId(medicine.id!, scheduledTime, attempt),
      title: 'Medicine Reminder',
      body: 'Time to take ${medicine.name}',
      scheduledTime: scheduledTZTime,
      payload:
          'medicine_${medicine.id}_${scheduledTime.millisecondsSinceEpoch}_$attempt',
      medicineName: medicine.name,
    );
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledTime,
    required String payload,
    required String medicineName,
  }) async {
    final AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'medication_alarms', // Different channel for alarms
          'Medication Alarms',
          channelDescription: 'Full-screen medication alarms',
          importance: Importance.max,
          priority: Priority.high,
          enableVibration: true,
          playSound: true,
          fullScreenIntent: true,
          category: AndroidNotificationCategory.alarm,
          visibility: NotificationVisibility.public,
          autoCancel: false, // Don't auto-cancel alarm
          ongoing: true, // Keep alarm active
          vibrationPattern: Int64List.fromList([
            0,
            1000,
            500,
            1000,
            500,
            1000,
          ]), // Strong vibration
          actions: [
            AndroidNotificationAction(
              'taken',
              '✓ Taken',
              showsUserInterface: true,
            ),
            AndroidNotificationAction(
              'skipped',
              '✗ Skip',
              showsUserInterface: true,
            ),
          ],
        );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
          categoryIdentifier: 'MEDICATION_ALARM',
          presentAlert: true,
          presentSound: true,
          presentBadge: true,
        );

    final NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledTime,
      platformChannelSpecifics,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  Future<void> showAlarmScreen(List<Medicine> medicines) async {
    final medicineNames = medicines.map((m) => m.name).join(', ');

    // Vibrate when alarm shows
    await Vibration.vibrate(pattern: [0, 1000, 500, 1000]);

    const AndroidNotificationDetails
    androidPlatformChannelSpecifics = AndroidNotificationDetails(
      _alarmChannelId,
      _alarmChannelName,
      channelDescription: _alarmChannelDescription,
      importance: Importance.max,
      priority: Priority.high,
      enableVibration: true,
      playSound: true,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
      autoCancel: false,
      ongoing: true,
      actions: [
        AndroidNotificationAction('taken', 'YES', showsUserInterface: true),
        AndroidNotificationAction('skipped', 'NO', showsUserInterface: true),
        AndroidNotificationAction('snooze', 'SNOOZE', showsUserInterface: true),
      ],
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
          categoryIdentifier: 'MEDICATION_ALARM',
          presentAlert: true,
          presentSound: true,
          presentBadge: true,
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch % 100000,
      'MEDICINE ALARM',
      'Time to take: $medicineNames',
      platformChannelSpecifics,
      payload: 'alarm_${medicines.map((m) => m.id).join('_')}',
    );
  }

  Future<void> showReminderNotification(String medicineName) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          _medicationChannelId,
          _medicationChannelName,
          channelDescription: _medicationChannelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          enableVibration: true,
          playSound: true,
        );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
          categoryIdentifier: 'MEDICATION_REMINDER',
          presentAlert: true,
          presentSound: true,
          presentBadge: true,
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch % 100000,
      'Medicine Reminder',
      'Don\'t forget to take $medicineName',
      platformChannelSpecifics,
    );
  }

  Future<void> showLowStockAlert(
    String medicineName,
    int remainingCount,
  ) async {
    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      ' LOW STOCK ALERT!',
      '$medicineName is running low ($remainingCount tablets left)\nTap to order now',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'low_stock_alerts',
          'Low Stock Alerts',
          channelDescription: 'Alerts when medicine stock is running low',
          importance: Importance.high,
          priority: Priority.high,
          enableVibration: true,
          playSound: true,
          color: Colors.red,
          ledColor: Colors.red,
          actions: [
            AndroidNotificationAction(
              'order_now',
              'Order Now',
              showsUserInterface: true,
            ),
            AndroidNotificationAction('dismiss', 'Dismiss'),
          ],
        ),
      ),
      payload: 'low_stock_$medicineName',
    );
  }

  Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  Future<void> cancelMedicineNotifications(int medicineId) async {
    final pendingNotifications = await _flutterLocalNotificationsPlugin
        .pendingNotificationRequests();

    for (final notification in pendingNotifications) {
      if (notification.payload?.contains('medicine_$medicineId') == true) {
        await _flutterLocalNotificationsPlugin.cancel(notification.id);
      }
    }
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap
    final payload = response.payload;
    final actionId = response.actionId;

    if (payload != null) {
      if (payload.startsWith('medicine_')) {
        // Handle medicine reminder tap
        _handleMedicineReminderAction(payload, actionId);
      } else if (payload.startsWith('low_stock_')) {
        // Handle low stock alert tap
        _handleLowStockAction(payload, actionId);
      } else if (payload.startsWith('pharmacy_')) {
        // Handle pharmacy options tap
        _handlePharmacyAction(payload, actionId);
      } else if (payload.startsWith('alarm_')) {
        // Handle alarm tap
        _handleAlarmAction(payload, actionId);
      }
    }
  }

  Future<void> _handleMedicineReminderAction(
    String payload,
    String? actionId,
  ) async {
    if (actionId == null) {
      // User tapped on notification itself - show alarm screen
      final parts = payload.split('_');
      if (parts.length >= 4) {
        final medicineId = int.tryParse(parts[1]);
        final scheduledTime = int.tryParse(parts[2]);
        final attempt = int.tryParse(parts[3]) ?? 1;

        if (medicineId != null && scheduledTime != null) {
          // Cancel this notification to prevent duplicates
          final notificationId = _generateNotificationId(
            medicineId,
            DateTime.fromMillisecondsSinceEpoch(scheduledTime),
            attempt,
          );
          await cancelNotification(notificationId);

          // Show alarm screen
          final medicine = await DatabaseService.getMedicineById(medicineId);
          if (medicine != null) {
            await _showAlarmScreenForMedicine(
              medicine,
              DateTime.fromMillisecondsSinceEpoch(scheduledTime),
              actionId,
            );
          }
        }
      }
      return;
    }

    switch (actionId) {
      case 'taken':
        await _markCurrentDoseAsTaken(int.parse(payload.split('_')[1]));
        break;
      case 'skipped':
        await _markCurrentDoseAsSkipped(int.parse(payload.split('_')[1]));
        break;
      case 'snooze':
        await _snoozeAlarm(int.parse(payload.split('_')[1]));
        break;
    }
  }

  Future<void> _showAlarmScreenForMedicine(
    Medicine medicine,
    DateTime scheduledTime,
    String? actionId,
  ) async {
    // Import the alarm screen and show it
    // For now, we'll handle the action directly but in a real app
    // you would navigate to a full-screen alarm interface

    // Vibrate to get user attention
    try {
      await Vibration.vibrate(pattern: [0, 1000, 500, 1000]);
    } catch (e) {
      debugPrint('Vibration error: $e');
    }

    // Show full-screen alarm notification
    await showAlarmScreen([medicine]);
  }

  Future<void> _handleAlarmAction(String payload, String? actionId) async {
    final parts = payload.split('_');
    if (parts.length >= 2) {
      final medicineIds = parts[1]
          .split('_')
          .map((id) => int.tryParse(id))
          .where((id) => id != null)
          .cast<int>()
          .toList();

      for (final medicineId in medicineIds) {
        if (actionId == 'taken') {
          await _markCurrentDoseAsTaken(medicineId);
        } else if (actionId == 'skipped') {
          await _markCurrentDoseAsSkipped(medicineId);
        } else if (actionId == 'snooze') {
          await _snoozeCurrentDose(medicineId);
        }
      }
    }
  }

  Future<void> _markCurrentDoseAsTaken(int medicineId) async {
    final now = DateTime.now();
    final doses = await DatabaseService.getDosesForMedicine(medicineId);
    final currentDose = doses.firstWhere(
      (dose) =>
          dose.status == DoseStatus.pending &&
          dose.scheduledTime.isBefore(now.add(const Duration(minutes: 5))),
      orElse: () => throw Exception('No current dose found'),
    );

    await DatabaseService.updateDoseStatus(currentDose, DoseStatus.taken);

    // Update medicine stock
    final medicine = await DatabaseService.getMedicineById(medicineId);
    if (medicine != null && medicine.tabletCount > 0) {
      final newStock = medicine.tabletCount - 1;
      await DatabaseService.updateMedicineStock(medicineId, newStock);

      // Check if stock is low after taking medicine
      if (newStock <= medicine.tabletThreshold) {
        await showLowStockAlert(medicine.name, newStock);
      }
    }
  }

  Future<void> _markCurrentDoseAsSkipped(int medicineId) async {
    final now = DateTime.now();
    final doses = await DatabaseService.getDosesForMedicine(medicineId);
    final currentDose = doses.firstWhere(
      (dose) =>
          dose.status == DoseStatus.pending &&
          dose.scheduledTime.isBefore(now.add(const Duration(minutes: 5))),
      orElse: () => throw Exception('No current dose found'),
    );

    await DatabaseService.updateDoseStatus(currentDose, DoseStatus.skipped);
  }

  int _generateNotificationId(
    int medicineId,
    DateTime scheduledTime,
    int attempt,
  ) {
    return '${medicineId}_${scheduledTime.millisecondsSinceEpoch}_$attempt'
        .hashCode
        .abs();
  }

  Future<void> _handleLowStockAction(String payload, String? actionId) async {
    if (actionId == 'order_now' || actionId == null) {
      // Extract medicine name from payload
      final medicineName = payload.replaceFirst('low_stock_', '');

      try {
        final medicines = await DatabaseService.getAllMedicines();
        final medicine = medicines.firstWhere(
          (m) => m.name.toLowerCase() == medicineName.toLowerCase(),
          orElse: () => throw Exception('Medicine not found'),
        );

        // Show pharmacy options notification
        await _showPharmacyOptionsNotification(medicine);
      } catch (e) {
        debugPrint('Error finding medicine: $e');
      }
    }
  }

  Future<void> _showPharmacyOptionsNotification(Medicine medicine) async {
    if (medicine.id == null) {
      debugPrint('Cannot show pharmacy options: Medicine ID is null');
      return;
    }

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000 + 1,
      'Pharmacy Options',
      'Choose where to order ${medicine.name}',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'pharmacy_options',
          'Pharmacy Options',
          channelDescription: 'Options to order medicine from pharmacy',
          importance: Importance.high,
          priority: Priority.high,
          actions: [
            AndroidNotificationAction(
              'medplus',
              'MedPlus Mart',
              showsUserInterface: true,
            ),
            AndroidNotificationAction(
              'zeno',
              'Zeno Health',
              showsUserInterface: true,
            ),
            AndroidNotificationAction(
              'local',
              'Local Pharmacy',
              showsUserInterface: true,
            ),
          ],
        ),
      ),
      payload: 'pharmacy_${medicine.id}',
    );
  }

  Future<void> _handlePharmacyAction(String payload, String? actionId) async {
    final medicineId = int.tryParse(payload.replaceFirst('pharmacy_', ''));

    if (medicineId != null && actionId != null) {
      try {
        final medicine = await DatabaseService.getMedicineById(medicineId);
        if (medicine != null) {
          switch (actionId) {
            case 'medplus':
              await PharmacyService.launchMedPlusMart();
              break;
            case 'zeno':
              await PharmacyService.launchZenoHealth();
              break;
            case 'local':
              // For local pharmacy, we'd need to navigate to the pharmacy screen
              // For now, show a message
              debugPrint('Navigate to local pharmacy for: ${medicine.name}');
              break;
          }
        } else {
          debugPrint('Medicine not found with ID: $medicineId');
        }
      } catch (e) {
        debugPrint('Error handling pharmacy action: $e');
      }
    } else {
      debugPrint(
        'Invalid pharmacy action payload: $payload or actionId: $actionId',
      );
    }
  }

  Future<void> _snoozeAlarm(int medicineId) async {
    try {
      final medicine = await DatabaseService.getMedicineById(medicineId);
      if (medicine != null) {
        // Get current dose for this medicine
        final doses = await DatabaseService.getDosesForMedicine(medicineId);
        final currentDose = doses.firstWhere(
          (dose) =>
              dose.status == DoseStatus.pending &&
              dose.scheduledTime.isBefore(
                DateTime.now().add(const Duration(minutes: 5)),
              ),
          orElse: () => throw Exception('No current dose found'),
        );

        // Cancel current notification
        final notificationId = _generateNotificationId(
          medicineId,
          currentDose.scheduledTime,
          1,
        );
        await cancelNotification(notificationId);

        // Schedule new notification for 10 minutes later
        final snoozeTime = DateTime.now().add(const Duration(minutes: 10));

        await _flutterLocalNotificationsPlugin.zonedSchedule(
          snoozeTime.millisecondsSinceEpoch,
          'MEDICINE SNOOZED',
          'Snoozed: ${medicine.name}\nNext reminder at ${_formatTime(snoozeTime)}',
          tz.TZDateTime.from(snoozeTime, tz.local),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              _medicationChannelId,
              _medicationChannelName,
              channelDescription: _medicationChannelDescription,
              importance: Importance.high,
              priority: Priority.high,
              enableVibration: true,
              playSound: true,
              actions: [
                AndroidNotificationAction(
                  'taken',
                  'TAKE NOW',
                  showsUserInterface: true,
                ),
                AndroidNotificationAction(
                  'snooze',
                  'SNOOZE AGAIN',
                  showsUserInterface: true,
                ),
              ],
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload:
              'alarm_${medicine.id}_${snoozeTime.millisecondsSinceEpoch}_2',
        );

        debugPrint(
          'Snoozed alarm for ${medicine.name} until ${_formatTime(snoozeTime)}',
        );
      }
    } catch (e) {
      debugPrint('Error snoozing alarm: $e');
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _snoozeCurrentDose(int medicineId) async {
    try {
      final now = DateTime.now();
      final doses = await DatabaseService.getDosesForMedicine(medicineId);
      final currentDose = doses.firstWhere(
        (dose) =>
            dose.status == DoseStatus.pending &&
            dose.scheduledTime.isBefore(now.add(const Duration(minutes: 5))),
        orElse: () => throw Exception('No current dose found'),
      );

      // Snooze for 10 minutes by default
      final snoozeUntil = now.add(const Duration(minutes: 10));

      // Update dose in database
      await DatabaseService.snoozeDose(currentDose.id!, snoozeUntil);

      // Schedule notification for snoozed time
      await scheduleNotification(
        id: currentDose.id!,
        title: 'Medicine Reminder - Snoozed',
        body: 'Time to take your medicine (snoozed)',
        scheduledTime: tz.TZDateTime.from(snoozeUntil, tz.local),
        payload: 'medicine_${medicineId}_${snoozeUntil.millisecondsSinceEpoch}',
        medicineName: 'Medicine',
      );

      // Show confirmation notification
      await _flutterLocalNotificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch % 100000,
        'Medicine Snoozed',
        'Reminder snoozed for 10 minutes',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _medicationChannelId,
            _medicationChannelName,
            channelDescription: _medicationChannelDescription,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
      );

      debugPrint('Snoozed dose ${currentDose.id} until $snoozeUntil');
    } catch (e) {
      debugPrint('Error snoozing dose: $e');
    }
  }
}
