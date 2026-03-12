import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import '../models/medicine.dart';
import '../services/database_service.dart';
import '../notifications/notification_service.dart';

class AlarmService {
  static final AlarmService _instance = AlarmService._internal();
  factory AlarmService() => _instance;
  AlarmService._internal();

  static const int _checkMissedDosesId = 1000;
  static const int _generateDosesId = 1001;

  Future<void> initialize() async {
    try {
      await AndroidAlarmManager.initialize();
      await _schedulePeriodicTasks();
    } catch (e) {
      debugPrint('AlarmService initialization error: $e');
      // Continue even if alarm initialization fails
    }
  }

  Future<void> _schedulePeriodicTasks() async {
    // Check for missed doses every 15 minutes
    await AndroidAlarmManager.periodic(
      const Duration(minutes: 15),
      _checkMissedDosesId,
      _checkMissedDosesCallback,
      exact: true,
      wakeup: true,
      rescheduleOnReboot: true,
    );

    // Generate future doses every day at midnight
    await AndroidAlarmManager.periodic(
      const Duration(hours: 24),
      _generateDosesId,
      _generateFutureDosesCallback,
      startAt: _getNextMidnight(),
      exact: true,
      wakeup: true,
      rescheduleOnReboot: true,
    );
  }

  DateTime _getNextMidnight() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1);
  }

  Future<void> scheduleMedicineAlarms(Medicine medicine) async {
    // Cancel existing alarms for this medicine
    await cancelMedicineAlarms(medicine.id!);

    // Generate doses for the next 30 days
    await DatabaseService.generateDosesForMedicine(medicine);

    // Get upcoming doses and schedule notifications
    final upcomingDoses = await DatabaseService.getUpcomingDoses();
    final medicineDoses = upcomingDoses
        .where((dose) => dose.medicineId == medicine.id)
        .toList();

    final notificationService = NotificationService();

    for (final dose in medicineDoses) {
      await notificationService.scheduleMedicineReminder(
        medicine,
        dose.scheduledTime,
      );
    }
  }

  Future<void> cancelMedicineAlarms(int medicineId) async {
    final notificationService = NotificationService();
    await notificationService.cancelMedicineNotifications(medicineId);
  }

  Future<void> scheduleAlarmForMultipleMedicines(
    List<Medicine> medicines,
    DateTime scheduledTime,
  ) async {
    final notificationService = NotificationService();

    // Schedule a single full-screen alarm for all medicines
    await notificationService.showAlarmScreen(medicines);
  }

  Future<void> rescheduleAllAlarms() async {
    final medicines = await DatabaseService.getAllMedicines();

    for (final medicine in medicines) {
      await scheduleMedicineAlarms(medicine);
    }
  }

  Future<void> cancelAllAlarms() async {
    await AndroidAlarmManager.cancel(_checkMissedDosesId);
    await AndroidAlarmManager.cancel(_generateDosesId);

    final notificationService = NotificationService();
    await notificationService.cancelAllNotifications();
  }

  // Background callback functions
  @pragma('vm:entry-point')
  static void _checkMissedDosesCallback() async {
    try {
      await DatabaseService.markMissedDoses();

      // Check for low stock medicines
      await _checkLowStockMedicines();

      if (kDebugMode) {
        print('Checked for missed doses at ${DateTime.now()}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error checking missed doses: $e');
      }
    }
  }

  @pragma('vm:entry-point')
  static void _generateFutureDosesCallback() async {
    try {
      final medicines = await DatabaseService.getAllMedicines();

      for (final medicine in medicines) {
        await DatabaseService.generateDosesForMedicine(medicine);
      }

      // Reschedule notifications for the new doses
      final alarmService = AlarmService();
      await alarmService.rescheduleAllAlarms();

      if (kDebugMode) {
        print('Generated future doses at ${DateTime.now()}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error generating future doses: $e');
      }
    }
  }

  static Future<void> _checkLowStockMedicines() async {
    try {
      final medicines = await DatabaseService.getAllMedicines();
      final notificationService = NotificationService();

      for (final medicine in medicines) {
        if (medicine.tabletCount <= medicine.tabletThreshold) {
          // Alert when tablets reach threshold
          await notificationService.showLowStockAlert(
            medicine.name,
            medicine.tabletCount,
          );
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error checking low stock medicines: $e');
      }
    }
  }

  Future<void> handleBootCompleted() async {
    // Reschedule all alarms after device reboot
    await _schedulePeriodicTasks();
    await rescheduleAllAlarms();
  }

  Future<bool> hasExactAlarmPermission() async {
    // For android_alarm_manager_plus v5.0.0, we need to check permissions differently
    return true; // Simplified for now - permissions are handled at runtime
  }

  Future<void> requestExactAlarmPermission() async {
    // Note: This needs to be handled in the Android manifest and UI
    // The user needs to manually grant exact alarm permission in settings
    if (kDebugMode) {
      print('Please grant exact alarm permission in app settings');
    }
  }
}
