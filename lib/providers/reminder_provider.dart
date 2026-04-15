import 'package:flutter/material.dart';

import '../core/models/reminder.dart';
import '../data/local/database_service.dart';
import '../services/location_monitor_service.dart';
import '../services/notification_service.dart';

class ReminderProvider extends ChangeNotifier {
  final DatabaseService _database = DatabaseService.instance;
  final LocationMonitorService _monitor = LocationMonitorService();

  List<Reminder> _reminders = [];
  bool _isMonitoring = false;
  PendingAlert? _pendingAlert;

  List<Reminder> get reminders => _reminders;
  bool get isMonitoring => _isMonitoring;
  PendingAlert? get pendingAlert => _pendingAlert;

  Future<void> loadReminders() async {
    // Keep same list reference so LocationMonitorService sees updates.
    final fresh = await _database.getReminders();
    _reminders
      ..clear()
      ..addAll(fresh);
    notifyListeners();
  }

  Future<void> addReminder({
    required String message,
    required double latitude,
    required double longitude,
    List<String> checklist = const [],
    TimeOfDay? timeStart,
    TimeOfDay? timeEnd,
    int radiusMeters = 300,
  }) async {
    final reminder = Reminder(
      id: null,
      message: message,
      latitude: latitude,
      longitude: longitude,
      createdAt: DateTime.now(),
      checklist: checklist,
      timeWindowStart: timeStart,
      timeWindowEnd: timeEnd,
      triggerDistanceMeters: radiusMeters,
    );
    await _database.insertReminder(reminder);
    await loadReminders();
  }

  Future<void> startMonitoring() async {
    if (_isMonitoring) return;
    _isMonitoring = true;
    notifyListeners();

    await _monitor.start(
      reminders: _reminders,
      onTriggered: (reminder, distanceMeters) async {
        await _database.markReminderTriggered(reminder);
        _pendingAlert = PendingAlert(
          title: 'Destination',
          message: reminder.message,
          createdAtIso: reminder.createdAt.toIso8601String(),
          distanceMeters: distanceMeters.round(),
          radiusMeters: reminder.triggerDistanceMeters,
        );
        await NotificationService.instance.showReminderNotification(
          title: 'GeoReminder',
          body: reminder.message,
          payload: _pendingAlert!.toPayload(),
        );
        await loadReminders();
        notifyListeners();
      },
    );
  }

  Future<void> stopMonitoring() async {
    _isMonitoring = false;
    notifyListeners();
    await _monitor.stop();
  }

  void clearPendingAlert() {
    _pendingAlert = null;
    notifyListeners();
  }
}

class PendingAlert {
  const PendingAlert({
    required this.title,
    required this.message,
    required this.createdAtIso,
    required this.distanceMeters,
    required this.radiusMeters,
  });

  final String title;
  final String message;
  final String createdAtIso;
  final int distanceMeters;
  final int radiusMeters;

  String toPayload() {
    // simple `|` separated payload for notification tap
    return '$title|$message|$createdAtIso|$distanceMeters|$radiusMeters';
  }

  static PendingAlert? fromPayload(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    final parts = payload.split('|');
    if (parts.length < 5) return null;
    return PendingAlert(
      title: parts[0],
      message: parts[1],
      createdAtIso: parts[2],
      distanceMeters: int.tryParse(parts[3]) ?? 0,
      radiusMeters: int.tryParse(parts[4]) ?? 0,
    );
  }
}
