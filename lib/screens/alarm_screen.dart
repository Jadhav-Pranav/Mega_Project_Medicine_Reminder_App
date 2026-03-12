import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vibration/vibration.dart';
import '../models/medicine.dart';
import '../services/database_service.dart';
import '../notifications/notification_service.dart';

class AlarmScreen extends StatefulWidget {
  final List<Medicine> medicines;

  const AlarmScreen({super.key, required this.medicines});

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> with WidgetsBindingObserver {
  bool _isVibrating = true;
  int _vibrationCount = 0;
  static const int _maxVibrations = 20;
  int _snoozeCount = 0;
  static const int _maxSnoozes = 3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startAlarm();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopVibration();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _stopVibration();
    } else if (state == AppLifecycleState.resumed && _isVibrating) {
      _startVibration();
    }
  }

  void _startAlarm() {
    _startVibration();
    _playAlarmSound();
  }

  Future<void> _startVibration() async {
    if (_vibrationCount >= _maxVibrations) return;

    try {
      await Vibration.vibrate(pattern: [0, 1000, 500, 1000]);
      _vibrationCount++;

      // Continue vibrating
      Future.delayed(const Duration(seconds: 3), () {
        if (_isVibrating && mounted) {
          _startVibration();
        }
      });
    } catch (e) {
      debugPrint('Vibration error: $e');
    }
  }

  void _stopVibration() {
    _isVibrating = false;
    Vibration.cancel();
  }

  void _playAlarmSound() {
    // This would play a loud alarm sound
    // For now, we'll use the system notification sound
  }

  Future<void> _handleTaken() async {
    _stopVibration();

    try {
      final now = DateTime.now();

      for (final medicine in widget.medicines) {
        // Find and mark current dose as taken
        final doses = await DatabaseService.getDosesForMedicine(medicine.id!);
        final currentDose = doses.firstWhere(
          (dose) =>
              dose.status == DoseStatus.pending &&
              dose.scheduledTime.isBefore(now.add(const Duration(minutes: 5))),
          orElse: () => doses.firstWhere(
            (dose) => dose.status == DoseStatus.pending,
            orElse: () => throw Exception('No pending dose found'),
          ),
        );

        await DatabaseService.updateDoseStatus(currentDose, DoseStatus.taken);

        // Update medicine stock
        if (medicine.tabletCount > 0) {
          await DatabaseService.updateMedicineStock(
            medicine.id!,
            medicine.tabletCount - 1,
          );
        }

        // Add to history
        final history = DoseHistory(
          medicineId: medicine.id!,
          medicineName: medicine.name,
          scheduledTime: currentDose.scheduledTime,
          status: DoseStatus.taken,
          actionTime: now,
        );
        await DatabaseService.insertDoseHistory(history);
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error marking doses as taken: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleSnooze() async {
    _stopVibration();

    if (_snoozeCount >= _maxSnoozes) {
      // Max snoozes reached, mark as missed
      await _handleMissed();
      return;
    }

    _snoozeCount++;

    // Schedule snooze alarm
    final snoozeTime = DateTime.now().add(const Duration(minutes: 5));

    // Show snooze notification
    final notificationService = NotificationService();
    for (final medicine in widget.medicines) {
      await notificationService.scheduleMedicineReminder(medicine, snoozeTime);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _handleMissed() async {
    _stopVibration();

    try {
      final now = DateTime.now();

      for (final medicine in widget.medicines) {
        // Find and mark current dose as missed
        final doses = await DatabaseService.getDosesForMedicine(medicine.id!);
        final currentDose = doses.firstWhere(
          (dose) =>
              dose.status == DoseStatus.pending &&
              dose.scheduledTime.isBefore(now.add(const Duration(minutes: 5))),
          orElse: () => doses.firstWhere(
            (dose) => dose.status == DoseStatus.pending,
            orElse: () => throw Exception('No pending dose found'),
          ),
        );

        await DatabaseService.updateDoseStatus(currentDose, DoseStatus.missed);

        // Add to history
        final history = DoseHistory(
          medicineId: medicine.id!,
          medicineName: medicine.name,
          scheduledTime: currentDose.scheduledTime,
          status: DoseStatus.missed,
          actionTime: now,
        );
        await DatabaseService.insertDoseHistory(history);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error marking dose as missed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.9),
              Colors.black.withValues(alpha: 0.95),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              // Large Clock Display
              _buildLargeClock(),
              const SizedBox(height: 20),
              // Medicine Info
              _buildMedicineInfo(),
              const Spacer(),
              // Action Buttons
              _buildClockActionButtons(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLargeClock() {
    final now = DateTime.now();
    final timeString =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Text(
            timeString,
            style: GoogleFonts.poppins(
              fontSize: 80,
              fontWeight: FontWeight.w300,
              color: Colors.white,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${now.day.toString().padLeft(2, '0')} ${_getMonthName(now.month)} ${now.year}',
            style: GoogleFonts.poppins(
              fontSize: 18,
              color: Colors.white.withValues(alpha: 0.7),
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    return months[month - 1];
  }

  Widget _buildMedicineInfo() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(Icons.alarm, color: Colors.white, size: 32),
          const SizedBox(height: 12),
          Text(
            'MEDICINE REMINDER',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w500,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          ...widget.medicines.map(
            (medicine) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                medicine.name,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClockActionButtons() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // Snooze Button
          Expanded(
            child: GestureDetector(
              onTap: _handleSnooze,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(Icons.snooze, color: Colors.white, size: 32),
                    const SizedBox(height: 8),
                    Text(
                      'SNOOZE',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      '5 min',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Stop Button
          Expanded(
            child: GestureDetector(
              onTap: _handleTaken,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.withAlpha(25),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.red.withAlpha(128)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.stop, color: Colors.white, size: 32),
                    const SizedBox(height: 8),
                    Text(
                      'STOP',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      'Take Medicine',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
