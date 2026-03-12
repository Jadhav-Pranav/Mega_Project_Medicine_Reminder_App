# MediMate App Structure

## 📁 Directory Organization

### **📱 Main App Files**
- `main.dart` - App entry point and initialization

### **🔧 Core Directories**

#### **📂 `/constants/`**
- `app_constants.dart` - App-wide constants (channels, settings, etc.)

#### **📂 `/models/`**
- `medicine.dart` - Medicine data model
- `dose.dart` - Dose data model  
- `dose_history.dart` - Dose history data model

#### **📂 `/screens/`**
- `home_screen.dart` - Main dashboard
- `add_medicine_screen.dart` - Add new medicine
- `edit_medicine_screen.dart` - Edit existing medicine
- `alarm_screen.dart` - Full-screen clock-style alarm
- `calendar_history_screen.dart` - Dose history calendar
- `medicine_list_screen.dart` - List all medicines
- `pharmacy_screen.dart` - Pharmacy options
- `pharmacy_integration_screen.dart` - Pharmacy integration
- `loading_screen.dart` - App loading screen

#### **📂 `/services/`**
- `database_service.dart` - SQLite database operations
- `pharmacy_service.dart` - Pharmacy integration logic

#### **📂 `/notifications/`**
- `notification_service.dart` - Local notifications and alarms

#### **📂 `/alarms/`**
- `alarm_service.dart` - System alarm scheduling

#### **📂 `/providers/`**
- `medicine_provider.dart` - State management for medicines

#### **📂 `/themes/`**
- `app_theme.dart` - App theme and styling

#### **📂 `/helpers/`**
- `date_helpers.dart` - Date formatting utilities

## 🎯 Quick File Reference

### **Alarm System**
- 📄 `lib/screens/alarm_screen.dart` - Clock-style alarm UI
- 📄 `lib/notifications/notification_service.dart` - Alarm notifications
- 📄 `lib/alarms/alarm_service.dart` - Alarm scheduling

### **Calendar System**  
- 📄 `lib/screens/calendar_history_screen.dart` - Dose history calendar
- 📄 `lib/services/database_service.dart` - History data operations

### **Data Management**
- 📄 `lib/models/` - All data models
- 📄 `lib/services/database_service.dart` - Database operations
- 📄 `lib/providers/medicine_provider.dart` - State management

### **UI/UX**
- 📄 `lib/themes/app_theme.dart` - App theming
- 📄 `lib/helpers/date_helpers.dart` - Date utilities
- 📄 `lib/constants/app_constants.dart` - App constants

## 🚀 Getting Started

1. **Add Medicine**: Go to `add_medicine_screen.dart`
2. **Set Alarms**: Automatically handled by `alarm_service.dart`
3. **View History**: Check `calendar_history_screen.dart`
4. **Full-Screen Alarm**: Triggered by `notification_service.dart`

## 📱 App Features

- ✅ **Full-Screen Alarms** - Clock-style with snooze
- ✅ **Calendar History** - Visual dose tracking
- ✅ **Real-Time Updates** - Live data sync
- ✅ **Low Stock Alerts** - Pharmacy integration
- ✅ **Medicine Management** - Complete CRUD operations
