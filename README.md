<<<<<<< HEAD
# medicine_app

# Medicine Reminder App

A comprehensive Flutter medicine reminder application that helps users manage their medication schedules with reliable notifications and alarms.

## Features

### Core Functionality
- **Medicine Management**: Add medicines with name, tablet count, doses per day, and exact timing
- **Smart Alarms**: Reliable alarms that work even when phone is on silent, locked, or in DND mode
- **Dual Notifications**: Each dose triggers 2 alarms (primary + 5-minute follow-up)
- **Multiple Medicine Support**: Single alarm screen shows all medicines due at the same time
- **Full-Screen Notifications**: Alarm screen with vibration and YES/NO actions

### Dose Tracking
- **Interactive Actions**: YES (taken) reduces tablet count, NO (skipped) doesn't affect stock
- **Auto-Missed Detection**: Doses auto-marked as missed after 30-minute window
- **Calendar History**: Visual calendar showing taken/missed doses with color coding
- **Stock Management**: Automatic tablet count reduction only when dose is confirmed taken

### Smart Features
- **Low Stock Alerts**: Notifications when medicine stock is running low (≤5 tablets)
- **Pharmacy Integration**: Direct links to MedPlus Mart and Zeno Health apps
- **Order Management**: Send medicine orders via messaging apps
- **Stock Updates**: Add purchased tablets back to inventory

### Reliability
- **Background Processing**: Works when app is closed or in background
- **Boot Recovery**: Alarms automatically restart after device reboot
- **Battery Optimization**: Configured to work despite battery saving modes
- **Exact Alarms**: Uses Android's exact alarm scheduling for precision

## Technical Architecture

### Directory Structure
```
lib/
├── models/           # Data models (Medicine, Dose, DoseHistory)
├── services/         # Business logic (Database, Pharmacy, Notifications)
├── screens/          # UI screens (Home, Add Medicine, Calendar, etc.)
├── notifications/    # Notification management
├── alarms/          # Background alarm handling
├── widgets/         # Reusable UI components
└── utils/           # Utility functions
```

### Key Components

#### Data Models
- **Medicine**: Stores medicine details, schedule, and stock information
- **Dose**: Individual scheduled doses with status tracking
- **DoseHistory**: Historical record of all dose actions

#### Services
- **DatabaseService**: SQLite database operations
- **NotificationService**: Local notification management
- **AlarmService**: Background alarm scheduling
- **PharmacyService**: External pharmacy integration

#### Screens
- **HomeScreen**: Dashboard with upcoming doses and quick stats
- **AddMedicineScreen**: Form to add new medicines
- **MedicineListScreen**: List and manage medicines
- **CalendarHistoryScreen**: Calendar view of dose history
- **AlarmScreen**: Full-screen alarm interface
- **PharmacyIntegrationScreen**: Order medicines from pharmacies

## Dependencies

### Core
- `sqflite`: Local SQLite database
- `provider`: State management
- `shared_preferences`: User settings

### Notifications & Alarms
- `flutter_local_notifications`: Local notifications
- `android_alarm_manager_plus`: Background alarms
- `permission_handler`: Runtime permissions
- `vibration`: Haptic feedback

### UI & Utilities
- `google_fonts`: Typography
- `table_calendar`: Calendar widget
- `intl`: Date formatting
- `url_launcher`: External app links

## Android Configuration

### Permissions
The app requires these Android permissions:
- `RECEIVE_BOOT_COMPLETED`: Restart alarms after reboot
- `VIBRATE`: Vibration for alarms
- `WAKE_LOCK`: Wake device for alarms
- `SYSTEM_ALERT_WINDOW`: Full-screen notifications
- `USE_FULL_SCREEN_INTENT`: Alarm screen display
- `POST_NOTIFICATIONS`: Show notifications
- `SCHEDULE_EXACT_ALARM`: Precise alarm timing
- `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`: Bypass battery optimization

### Manifest Configuration
- Boot receivers for alarm recovery
- Notification channels for medication reminders
- Alarm service for background processing

## Setup Instructions

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Android Configuration
- Add notification sound file to `android/app/src/main/res/raw/notification_sound.mp3`
- Configure ProGuard rules if using obfuscation
- Test on Android 8.0+ for notification channel compatibility

### 3. Run the App
```bash
flutter run
```

## Usage Guide

### Adding a Medicine
1. Tap the + button on the Medicines tab
2. Enter medicine name and tablet count
3. Set number of doses per day
4. Configure exact times for each dose
5. Save to create automatic alarms

### Managing Alarms
- Alarms trigger automatically at scheduled times
- Full-screen alarm appears with vibration
- Tap YES to confirm dose taken (reduces stock)
- Tap NO to skip dose (no stock change)
- Snooze option for 5-minute delay

### Viewing History
- Calendar tab shows color-coded dose history
- Green: Taken, Red: Missed, Orange: Skipped
- Tap any date to see detailed dose information

### Ordering Medicines
- Low stock alerts appear automatically
- Access pharmacy integration from medicine details
- Send orders via messaging apps
- Update stock after purchase

## Pharmacy Integration

### Supported Pharmacies
- **MedPlus Mart**: https://play.google.com/store/apps/details?id=com.medplus.mobile.android
- **Zeno Health**: https://play.google.com/store/apps/details?id=com.zenohealth.android

### Order Process
1. Low stock alert triggers
2. User selects pharmacy and quantity
3. Order message sent via WhatsApp/messaging
4. After purchase, stock is updated in app

## Troubleshooting

### Common Issues
- **Alarms not working**: Check battery optimization settings
- **Notifications not showing**: Verify notification permissions
- **App crashes**: Ensure all dependencies are properly installed

### Permission Setup
- Go to Settings → Apps → Medicine Reminder
- Enable all requested permissions
- Add app to battery optimization whitelist
- Enable "Allow exact alarms" in system settings

## Future Enhancements

### Planned Features
- iOS support and cross-platform synchronization
- Medicine interaction warnings
- Doctor/ caregiver sharing
- Refill reminders based on usage patterns
- Integration with smart pill dispensers
- Export data for medical records

### Technical Improvements
- Cloud backup and sync
- Machine learning for adherence patterns
- Voice commands for dose confirmation
- Wear OS companion app

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Check the troubleshooting section
- Review the documentation for common solutions
=======
# Medimate
A Medicine Reminder App
>>>>>>> a159f342995bd33ba1a9f602029a0796cfc2719b
