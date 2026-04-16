   # GeoReminder (Flutter)

Location-based reminder app. Mark a destination on the map, save a reminder, and start monitoring. When you enter the destination radius, the app triggers **vibration + notification + an alarm-style full-screen screen** showing your reminder.

> **Project folder**: `d:\gowtham\georeminder_app`

## Main Goal

- **Never forget tasks at a place**: create reminder → mark location → start monitoring → get alerted near destination.

## APK (Release Build)

- **APK path (local)**: `build/app/outputs/flutter-apk/app-release.apk`
- **Share link (repo inside)**: `build/app/outputs/flutter-apk/app-release.apk`  
  (If this file is committed and pushed to GitHub, it can be downloaded from the repo path.)

## Features (Implemented)

- **Map-first UI**: `flutter_map` tiles (Carto Light/Dark) + current location button.
- **Mobile Login (Local)**: phone number + temporary OTP `123456` (no real SMS yet).
- **SQLite persistence**: `sqflite` stores reminders + user profile locally.
- **Reminder builder flow**:
  - Details page → **Mark location on map** → Map page destination mark → Save reminder → Start Monitoring.
- **SMART Time Window**:
  - `Any time` OR `Time range (Start/End)` — triggers only inside the selected time window.
- **Message OR Checklist**:
  - Normal message OR checklist items (sub-tasks) are supported.
- **Radius per reminder**:
  - 100m / 300m / 500m / 1km.
- **Battery optimization (adaptive accuracy)**:
  - Switches location accuracy based on distance to the nearest reminder (balanced ↔ high accuracy).
- **Trigger detection**:
  - Haversine distance calculation.
- **Alert behavior**:
  - High-priority notification + vibration.
  - On notification tap, an **alarm-style full-screen screen** opens.
- **Theme settings**:
  - Dark/Light mode + Sound toggle.
- **App icon**:
  - Launcher icon generated from `assets/app_logo.png`.

## Project Structure

- `lib/main.dart`: app bootstrap + providers.
- `lib/app.dart`: auth gate + navigation.
- `lib/ui/screens/login_screen.dart`: mobile login + temp OTP.
- `lib/ui/screens/create_reminder_screen.dart`: reminder details (message/checklist + time + radius).
- `lib/ui/screens/map_select_screen.dart`: map page (current location + mark destination + save + start monitoring).
- `lib/ui/screens/alarm_screen.dart`: full-screen alarm-style UI.
- `lib/data/local/database_service.dart`: SQLite schema + CRUD.
- `lib/services/location_monitor_service.dart`: position stream + time-window gate + adaptive accuracy + radius checks.
- `lib/services/notification_service.dart`: local notification integration.
- `android/app/src/main/AndroidManifest.xml`: permissions (`INTERNET`, location, notifications, vibration, full-screen intent).

## Requirements

- **Flutter**: Stable (project tested with Flutter 3.41.x via `puro`)
- **Android SDK**: Installed (platform-tools, build-tools, platforms)
- **Android device/emulator**
- **Location permission**: foreground/background as needed

## Setup (Windows) — Step by step

> Recommended: use `puro` to manage Flutter SDK for this project.

1. **Verify Flutter**

```bash
puro flutter --version
puro flutter doctor
```

2. **Fetch dependencies**

```bash
puro flutter pub get
```

3. **Run (connect device/emulator)**

```bash
puro flutter run
```

## Build APK (Release)

```bash
puro flutter build apk
```

Output:
- `build/app/outputs/flutter-apk/app-release.apk`

## How to Use (Step-by-step)

1. **Login**
   - Enter your mobile number.
   - OTP screen appears.
   - Enter temporary OTP: `123456`.

2. **Create Reminder (Details page)**
   - Choose **Message** or **Checklist**.
   - Choose `Any time` or `Time range`.
   - Select radius (100/300/500/1km).
   - Press **Mark location on map**.

3. **Map Select page**
   - Press **current location** button to jump to your location.
   - Tap the map to mark the destination.
   - Press **Save Reminder**.
   - Then press **Start Monitoring**.

4. **Trigger & Alert**
   - When you enter the destination radius, you get a notification + vibration.
   - Tap the notification to open a **full-screen alarm-style screen** showing reminder text + distance + radius details.

## Plus Points (Strengths)

- **Map-first UX**: location selection quick & clear.
- **Local-first**: reminders work without network dependency.
- **Offline-friendly**: SQLite persistence.
- **Flexible reminders**: message or checklist.
- **Time control**: Any time / time window.
- **Per-reminder radius**: precise control (100m–1km).
- **Battery-aware monitoring**: distance-based accuracy switching.
- **High-signal alerts**: vibration + high priority notification + full-screen screen.
- **Simple login**: one-device one-time login (local user_profile).
- **Clean structure**: services/providers separated.
- **Theming**: dark/light + sound toggle.
- **APK reproducible**: one command build.

## Minus Points (Known limitations)

- **No real OTP**: temporary OTP `123456` only (demo).
- **Background reliability varies by device**: due to OEM battery optimizations, monitoring may stop if the app is killed.

## Background / Foreground Service (Future)

For production-grade background monitoring:
- Foreground service + notification ongoing
- Battery optimization exclude steps
- (optional) `flutter_foreground_task` integration

