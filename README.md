# GeoReminder (Flutter Migration - Phase 2)

Premium location-based reminder app with OpenStreetMap, SQLite persistence, glassmorphism UI, and distance-triggered alerts.

## Implemented

- Flutter + Provider state management setup.
- OSM map using `flutter_map`.
- Double-tap pin placement on map.
- Local SQLite using `sqflite` with schema parity:
  - `user_profile(name, mobile, year)`
  - `alert_history(message, time, location)` plus trigger state columns.
- Haversine distance based monitor (300m default radius).
- Local notifications for triggered reminders.
- Dark/Light mode + Sound toggle.
- Glassmorphism inspired blue-white UI and integrated provided app logo.

## Project Structure

- `lib/main.dart`: app bootstrap + providers.
- `lib/ui/screens/home_screen.dart`: map, reminder creation, reminder history.
- `lib/data/local/database_service.dart`: SQLite schema + CRUD.
- `lib/services/location_monitor_service.dart`: position stream + Haversine checks.
- `lib/services/notification_service.dart`: local notification integration.

## Run in Android Studio

1. Install Flutter SDK and add it to PATH.
2. Open this folder in Android Studio.
3. Run these commands in terminal:
   - `flutter create .`
   - `flutter pub get`
4. Keep the existing `lib/`, `assets/`, and `pubspec.yaml` files.
5. Run the app on Android device/emulator.

## Android Background Robustness Notes

- Ensure runtime location permissions are granted (foreground + background).
- Use a foreground service for persistent geofence-like monitoring.
- Disable battery optimization for the app in device settings.
- For production-grade background reliability, integrate `flutter_foreground_task` or `workmanager` and run monitor logic in foreground service isolate.
