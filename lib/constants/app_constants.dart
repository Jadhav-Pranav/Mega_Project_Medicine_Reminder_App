class AppConstants {
  // App Info
  static const String appName = 'MediMate';
  static const String appVersion = '1.0.0';
  
  // Notification Channels
  static const String medicationChannelId = 'medication_reminders';
  static const String medicationChannelName = 'Medication Reminders';
  static const String medicationChannelDescription = 'Notifications for medication reminders';
  
  static const String alarmChannelId = 'medication_alarms';
  static const String alarmChannelName = 'Medication Alarms';
  static const String alarmChannelDescription = 'Full-screen alarms for medication reminders';
  
  // Alarm Settings
  static const int maxSnoozes = 3;
  static const int snoozeDurationMinutes = 5;
  static const int maxVibrations = 20;
  
  // Database
  static const String databaseName = 'medicine_reminder.db';
  static const int databaseVersion = 2;
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double borderRadius = 12.0;
  static const double cardElevation = 4.0;
}
