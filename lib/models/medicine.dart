import 'package:flutter/material.dart';

enum DoseStatus { taken, missed, skipped, pending, snoozed }

class Medicine {
  final int? id;
  final String name;
  final int tabletCount;
  final int tabletThreshold;
  final int dosesPerDay;
  final List<TimeOfDay> doseTimes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isActive;

  Medicine({
    this.id,
    required this.name,
    required this.tabletCount,
    this.tabletThreshold = 5,
    required this.dosesPerDay,
    required this.doseTimes,
    required this.createdAt,
    this.updatedAt,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'tablet_count': tabletCount,
      'tablet_threshold': tabletThreshold,
      'doses_per_day': dosesPerDay,
      'dose_times': doseTimes
          .map((time) => '${time.hour}:${time.minute}')
          .join(','),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_active': isActive ? 1 : 0,
    };
  }

  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      id: map['id'],
      name: map['name'],
      tabletCount: map['tablet_count'],
      tabletThreshold: map['tablet_threshold'] ?? 5,
      dosesPerDay: map['doses_per_day'],
      doseTimes: (map['dose_times'] as String)
          .split(',')
          .where((timeStr) => timeStr.isNotEmpty)
          .map((timeStr) {
            final parts = timeStr.split(':');
            return TimeOfDay(
              hour: int.parse(parts[0]),
              minute: int.parse(parts[1]),
            );
          })
          .toList(),
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'])
          : null,
      isActive: map['is_active'] == 1,
    );
  }

  Medicine copyWith({
    int? id,
    String? name,
    int? tabletCount,
    int? tabletThreshold,
    int? dosesPerDay,
    List<TimeOfDay>? doseTimes,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return Medicine(
      id: id ?? this.id,
      name: name ?? this.name,
      tabletCount: tabletCount ?? this.tabletCount,
      tabletThreshold: tabletThreshold ?? this.tabletThreshold,
      dosesPerDay: dosesPerDay ?? this.dosesPerDay,
      doseTimes: doseTimes ?? this.doseTimes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

class Dose {
  final int? id;
  final int medicineId;
  final DateTime scheduledTime;
  final DoseStatus status;
  final DateTime? takenAt;
  final DateTime? missedAt;
  final DateTime? createdAt;

  Dose({
    this.id,
    required this.medicineId,
    required this.scheduledTime,
    this.status = DoseStatus.pending,
    this.takenAt,
    this.missedAt,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicine_id': medicineId,
      'scheduled_time': scheduledTime.toIso8601String(),
      'status': status.index,
      'taken_at': takenAt?.toIso8601String(),
      'missed_at': missedAt?.toIso8601String(),
      'created_at':
          createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  factory Dose.fromMap(Map<String, dynamic> map) {
    return Dose(
      id: map['id'],
      medicineId: map['medicine_id'],
      scheduledTime: DateTime.parse(map['scheduled_time']),
      status: DoseStatus.values[map['status']],
      takenAt: map['taken_at'] != null ? DateTime.parse(map['taken_at']) : null,
      missedAt: map['missed_at'] != null
          ? DateTime.parse(map['missed_at'])
          : null,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'])
          : null,
    );
  }

  Dose copyWith({
    int? id,
    int? medicineId,
    DateTime? scheduledTime,
    DoseStatus? status,
    DateTime? takenAt,
    DateTime? missedAt,
    DateTime? createdAt,
  }) {
    return Dose(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      status: status ?? this.status,
      takenAt: takenAt ?? this.takenAt,
      missedAt: missedAt ?? this.missedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class DoseHistory {
  final int? id;
  final int medicineId;
  final String medicineName;
  final DateTime scheduledTime;
  final DoseStatus status;
  final DateTime? actionTime;
  final DateTime? createdAt;

  DoseHistory({
    this.id,
    required this.medicineId,
    required this.medicineName,
    required this.scheduledTime,
    required this.status,
    this.actionTime,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicine_id': medicineId,
      'medicine_name': medicineName,
      'scheduled_time': scheduledTime.toIso8601String(),
      'status': status.index,
      'action_time': actionTime?.toIso8601String(),
      'created_at':
          createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  factory DoseHistory.fromMap(Map<String, dynamic> map) {
    return DoseHistory(
      id: map['id'],
      medicineId: map['medicine_id'],
      medicineName: map['medicine_name'],
      scheduledTime: DateTime.parse(map['scheduled_time']),
      status: DoseStatus.values[map['status']],
      actionTime: map['action_time'] != null
          ? DateTime.parse(map['action_time'])
          : null,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'])
          : null,
    );
  }
}
