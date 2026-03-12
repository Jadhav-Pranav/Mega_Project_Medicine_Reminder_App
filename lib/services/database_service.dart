import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/medicine.dart';
import '../notifications/notification_service.dart';

class DatabaseService {
  static Database? _database;
  static const String _dbName = 'medicine_reminder.db';
  static const int _dbVersion = 2;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE medicines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        tablet_count INTEGER NOT NULL,
        tablet_threshold INTEGER NOT NULL DEFAULT 5,
        doses_per_day INTEGER NOT NULL,
        dose_times TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE doses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicine_id INTEGER NOT NULL,
        scheduled_time TEXT NOT NULL,
        status INTEGER NOT NULL DEFAULT 0,
        taken_at TEXT,
        missed_at TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (medicine_id) REFERENCES medicines (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE dose_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicine_id INTEGER NOT NULL,
        medicine_name TEXT NOT NULL,
        scheduled_time TEXT NOT NULL,
        status INTEGER NOT NULL,
        action_time TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (medicine_id) REFERENCES medicines (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_doses_medicine_id ON doses(medicine_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_doses_scheduled_time ON doses(scheduled_time)
    ''');

    await db.execute('''
      CREATE INDEX idx_dose_history_medicine_id ON dose_history(medicine_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_dose_history_scheduled_time ON dose_history(scheduled_time)
    ''');
  }

  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE medicines ADD COLUMN tablet_threshold INTEGER NOT NULL DEFAULT 5',
      );
    }
  }

  // Medicine operations
  static Future<int> insertMedicine(Medicine medicine) async {
    final db = await database;
    return await db.insert('medicines', medicine.toMap());
  }

  static Future<List<Medicine>> getAllMedicines() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'medicines',
      where: 'is_active = ?',
      whereArgs: [1],
      orderBy: 'created_at DESC',
    );

    return List.generate(maps.length, (i) => Medicine.fromMap(maps[i]));
  }

  static Future<Medicine?> getMedicineById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'medicines',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Medicine.fromMap(maps.first);
    }
    return null;
  }

  static Future<int> updateMedicine(Medicine medicine) async {
    final db = await database;
    return await db.update(
      'medicines',
      medicine.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [medicine.id],
    );
  }

  static Future<int> deleteMedicine(int id) async {
    final db = await database;
    return await db.delete('medicines', where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> updateMedicineStock(int id, int newCount) async {
    final db = await database;
    return await db.update(
      'medicines',
      {
        'tablet_count': newCount,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Dose operations
  static Future<int> insertDose(Dose dose) async {
    final db = await database;
    return await db.insert('doses', dose.toMap());
  }

  static Future<List<Dose>> getDosesForMedicine(
    int medicineId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;
    String whereClause = 'medicine_id = ?';
    List<dynamic> whereArgs = [medicineId];

    if (startDate != null) {
      whereClause += ' AND scheduled_time >= ?';
      whereArgs.add(startDate.toIso8601String());
    }

    if (endDate != null) {
      whereClause += ' AND scheduled_time <= ?';
      whereArgs.add(endDate.toIso8601String());
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'doses',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'scheduled_time ASC',
    );

    return List.generate(maps.length, (i) => Dose.fromMap(maps[i]));
  }

  static Future<List<Dose>> getPendingDoses() async {
    final db = await database;
    final now = DateTime.now();
    final List<Map<String, dynamic>> maps = await db.query(
      'doses',
      where: 'status = ? AND scheduled_time <= ?',
      whereArgs: [DoseStatus.pending.index, now.toIso8601String()],
      orderBy: 'scheduled_time ASC',
    );

    return List.generate(maps.length, (i) => Dose.fromMap(maps[i]));
  }

  static Future<List<Dose>> getUpcomingDoses({int hoursAhead = 24}) async {
    final db = await database;
    final now = DateTime.now();
    final endTime = now.add(Duration(hours: hoursAhead));

    final List<Map<String, dynamic>> maps = await db.query(
      'doses',
      where: 'status = ? AND scheduled_time BETWEEN ? AND ?',
      whereArgs: [
        DoseStatus.pending.index,
        now.toIso8601String(),
        endTime.toIso8601String(),
      ],
      orderBy: 'scheduled_time ASC',
    );

    return List.generate(maps.length, (i) => Dose.fromMap(maps[i]));
  }

  static Future<List<Dose>> getTodayDoses() async {
    final db = await database;
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final List<Map<String, dynamic>> maps = await db.query(
      'doses',
      where: 'status = ? AND scheduled_time BETWEEN ? AND ?',
      whereArgs: [
        DoseStatus.pending.index,
        startOfDay.toIso8601String(),
        endOfDay.toIso8601String(),
      ],
      orderBy: 'scheduled_time ASC',
    );

    return List.generate(maps.length, (i) => Dose.fromMap(maps[i]));
  }

  static Future<List<Dose>> getTomorrowDoses() async {
    final db = await database;
    final now = DateTime.now();
    final startOfTomorrow = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(const Duration(days: 1));
    final endOfTomorrow = startOfTomorrow.add(const Duration(days: 1));

    final List<Map<String, dynamic>> maps = await db.query(
      'doses',
      where: 'status = ? AND scheduled_time BETWEEN ? AND ?',
      whereArgs: [
        DoseStatus.pending.index,
        startOfTomorrow.toIso8601String(),
        endOfTomorrow.toIso8601String(),
      ],
      orderBy: 'scheduled_time ASC',
    );

    return List.generate(maps.length, (i) => Dose.fromMap(maps[i]));
  }

  static Future<List<Dose>> getAllPendingDoses() async {
    final db = await database;
    final now = DateTime.now();

    final List<Map<String, dynamic>> maps = await db.query(
      'doses',
      where: 'status = ? AND scheduled_time >= ?',
      whereArgs: [DoseStatus.pending.index, now.toIso8601String()],
      orderBy: 'scheduled_time ASC',
    );

    return List.generate(maps.length, (i) => Dose.fromMap(maps[i]));
  }

  static Future<int> updateDoseStatus(Dose dose, DoseStatus newStatus) async {
    final db = await database;
    final now = DateTime.now();

    Map<String, dynamic> updateData = {'status': newStatus.index};

    if (newStatus == DoseStatus.taken) {
      updateData['taken_at'] = now.toIso8601String();
    } else if (newStatus == DoseStatus.missed) {
      updateData['missed_at'] = now.toIso8601String();
    }

    return await db.update(
      'doses',
      updateData,
      where: 'id = ?',
      whereArgs: [dose.id],
    );
  }

  // Dose history operations
  static Future<int> insertDoseHistory(DoseHistory history) async {
    final db = await database;
    return await db.insert('dose_history', history.toMap());
  }

  static Future<List<DoseHistory>> getDoseHistory({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;
    String whereClause = '1=1';
    List<dynamic> whereArgs = [];

    if (startDate != null) {
      whereClause += ' AND scheduled_time >= ?';
      whereArgs.add(startDate.toIso8601String());
    }

    if (endDate != null) {
      whereClause += ' AND scheduled_time <= ?';
      whereArgs.add(endDate.toIso8601String());
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'dose_history',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'scheduled_time DESC',
    );

    return List.generate(maps.length, (i) => DoseHistory.fromMap(maps[i]));
  }

  static Future<List<DoseHistory>> getDoseHistoryForDate(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return await getDoseHistory(startDate: startOfDay, endDate: endOfDay);
  }

  // Utility methods
  static Future<void> generateDosesForMedicine(
    Medicine medicine, {
    int daysAhead = 30,
  }) async {
    final db = await database;
    final now = DateTime.now();

    // Delete existing future doses for this medicine
    await db.delete(
      'doses',
      where: 'medicine_id = ? AND scheduled_time > ?',
      whereArgs: [medicine.id, now.toIso8601String()],
    );

    for (int day = 0; day < daysAhead; day++) {
      final currentDate = now.add(Duration(days: day));

      for (final doseTime in medicine.doseTimes) {
        final scheduledTime = DateTime(
          currentDate.year,
          currentDate.month,
          currentDate.day,
          doseTime.hour,
          doseTime.minute,
        );

        // Only create future doses
        if (scheduledTime.isAfter(now)) {
          final dose = Dose(
            medicineId: medicine.id!,
            scheduledTime: scheduledTime,
          );

          await insertDose(dose);
        }
      }
    }
  }

  static Future<void> markMissedDoses() async {
    final db = await database;
    final now = DateTime.now();
    final missedThreshold = now.subtract(
      const Duration(minutes: 30),
    ); // 30 minute window

    final List<Map<String, dynamic>> maps = await db.query(
      'doses',
      where: 'status = ? AND scheduled_time < ?',
      whereArgs: [DoseStatus.pending.index, missedThreshold.toIso8601String()],
    );

    for (final map in maps) {
      final dose = Dose.fromMap(map);
      await updateDoseStatus(dose, DoseStatus.missed);

      // Add to history
      final medicine = await getMedicineById(dose.medicineId);
      if (medicine != null) {
        final history = DoseHistory(
          medicineId: dose.medicineId,
          medicineName: medicine.name,
          scheduledTime: dose.scheduledTime,
          status: DoseStatus.missed,
          actionTime: now,
        );
        await insertDoseHistory(history);
      }
    }
  }

  static Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  // Snooze related methods
  static Future<void> snoozeDose(int doseId, DateTime snoozeUntil) async {
    final db = await database;
    await db.update(
      'doses',
      {
        'scheduled_time': snoozeUntil.toIso8601String(),
        'status': DoseStatus.snoozed.index,
      },
      where: 'id = ?',
      whereArgs: [doseId],
    );
  }

  static Future<List<Dose>> getSnoozedDoses() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'doses',
      where: 'status = ?',
      whereArgs: [DoseStatus.snoozed.index],
      orderBy: 'scheduled_time ASC',
    );
    return List.generate(maps.length, (i) => Dose.fromMap(maps[i]));
  }

  static Future<void> checkAndRescheduleSnoozedDoses() async {
    final snoozedDoses = await getSnoozedDoses();
    final now = DateTime.now();
    final db = await database;

    for (final dose in snoozedDoses) {
      if (dose.scheduledTime.isBefore(now)) {
        // Get medicine name
        final medicine = await getMedicineById(dose.medicineId);
        final medicineName = medicine?.name ?? 'Medicine';

        // Reschedule the snoozed dose
        await db.update(
          'doses',
          {'status': DoseStatus.pending.index},
          where: 'id = ?',
          whereArgs: [dose.id],
        );

        // Schedule notification for the snoozed dose
        final notificationService = NotificationService();
        await notificationService.scheduleNotification(
          id: dose.id!,
          title: 'Medicine Reminder',
          body: 'Time to take $medicineName',
          scheduledTime: tz.TZDateTime.from(dose.scheduledTime, tz.local),
          payload:
              'medicine_${dose.medicineId}_${dose.scheduledTime.millisecondsSinceEpoch}',
          medicineName: medicineName,
        );
      }
    }
  }
}
