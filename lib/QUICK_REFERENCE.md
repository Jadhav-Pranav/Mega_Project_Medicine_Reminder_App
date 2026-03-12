# 🚀 MediMate Quick Reference

## 📱 **Core Files - What You Need Most**

### **⏰ Alarm Issues?**
- 📄 `lib/screens/alarm_screen.dart` - Full-screen alarm UI
- 📄 `lib/notifications/notification_service.dart` - Alarm notifications
- 📄 `lib/alarms/alarm_service.dart` - Alarm scheduling

### **📅 Calendar Issues?**
- 📄 `lib/screens/calendar_history_screen.dart` - Calendar UI
- 📄 `lib/services/database_service.dart` - History data

### **💊 Medicine Management?**
- 📄 `lib/screens/add_medicine_screen.dart` - Add medicine
- 📄 `lib/screens/edit_medicine_screen.dart` - Edit medicine
- 📄 `lib/screens/medicine_list_screen.dart` - List medicines

### **🏪 Pharmacy/Low Stock?**
- 📄 `lib/screens/pharmacy_screen.dart` - Pharmacy options
- 📄 `lib/services/app_detection_service.dart` - Amazon-style app detection
- 📄 `lib/services/APP_DETECTION_EXPLANATION.md` - How it works
- 📄 `lib/screens/home_screen.dart` - Low stock alerts

## 🎯 **Common Tasks**

### **Add New Medicine:**
1. Open: `lib/screens/add_medicine_screen.dart`
2. Fill form → Save → Auto-schedules alarms

### **Fix Alarm Not Working:**
1. Check: `lib/notifications/notification_service.dart` (lines 200-250)
2. Check: `lib/alarms/alarm_service.dart` (lines 82-96)
3. Verify: Alarm channel constants in `lib/constants/app_constants.dart`

### **Fix Calendar Not Showing:**
1. Check: `lib/screens/calendar_history_screen.dart` (lines 44-60)
2. Verify: Data loading in `_loadHistoryData()`
3. Check: Database operations in `lib/services/database_service.dart`

### **Update App Theme:**
1. Edit: `lib/themes/app_theme.dart`
2. Modify colors, fonts, styles

### **Change App Constants:**
1. Edit: `lib/constants/app_constants.dart`
2. Update channels, settings, UI values

## 📂 **Directory Navigation**

```
lib/
├── 📱 main.dart                 # App start
├── 📄 README.md               # Full documentation
├── 📄 QUICK_REFERENCE.md      # This file
├── 📂 constants/               # App constants
├── 📂 models/                 # Data models
├── 📂 screens/                # UI screens (9 files)
├── 📂 services/               # Database & external APIs
├── 📂 notifications/           # Push notifications
├── 📂 alarms/                 # System alarms
├── 📂 providers/              # State management
├── 📂 themes/                 # App styling
├── 📂 helpers/                # Utility functions
└── 📂 widgets/                # Reusable components
```

## 🔧 **Quick Fixes**

### **Alarm Not Triggering:**
```dart
// Check these lines:
lib/notifications/notification_service.dart:210-220  // Alarm channel
lib/alarms/alarm_service.dart:88-96           // Alarm scheduling
```

### **Calendar Not Updating:**
```dart
// Check these lines:
lib/screens/calendar_history_screen.dart:44-60   // Data loading
lib/services/database_service.dart:250-276     // History queries
```

### **UI Issues:**
```dart
// Check these files:
lib/themes/app_theme.dart                    // App theming
lib/constants/app_constants.dart              // App constants
```

## 🎯 **Find Files Fast**

- **Alarm**: `lib/screens/alarm_screen.dart`
- **Calendar**: `lib/screens/calendar_history_screen.dart`
- **Home**: `lib/screens/home_screen.dart`
- **Add Medicine**: `lib/screens/add_medicine_screen.dart`
- **Notifications**: `lib/notifications/notification_service.dart`
- **Database**: `lib/services/database_service.dart`
- **Constants**: `lib/constants/app_constants.dart`
- **Theme**: `lib/themes/app_theme.dart`

**📱 Everything is now organized for easy access!**
