import 'dart:async';
import 'dart:math';

import 'package:geolocator/geolocator.dart';

import '../core/models/reminder.dart';

typedef ReminderTriggered = Future<void> Function(Reminder reminder, double distanceMeters);

class LocationMonitorService {
  StreamSubscription<Position>? _positionSub;
  _PowerMode _mode = _PowerMode.balanced;

  Future<void> start({
    required List<Reminder> reminders,
    required ReminderTriggered onTriggered,
  }) async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      await Geolocator.requestPermission();
    }

    await _restartStream(
      reminders: reminders,
      onTriggered: onTriggered,
      mode: _PowerMode.balanced,
    );
  }

  Future<void> _restartStream({
    required List<Reminder> reminders,
    required ReminderTriggered onTriggered,
    required _PowerMode mode,
  }) async {
    _mode = mode;
    final settings = switch (mode) {
      _PowerMode.high => const LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          distanceFilter: 20,
        ),
      _PowerMode.balanced => const LocationSettings(
          accuracy: LocationAccuracy.medium,
          distanceFilter: 80,
        ),
    };

    await _positionSub?.cancel();
    _positionSub = Geolocator.getPositionStream(locationSettings: settings)
        .listen((position) async {
      final now = DateTime.now();

      // Battery optimization: switch mode based on nearest reminder.
      final nearest = _nearestDistanceMeters(
        position.latitude,
        position.longitude,
        reminders.where((r) => !r.isDone).toList(),
      );
      if (nearest != null) {
        if (nearest < 700 && _mode != _PowerMode.high) {
          await _restartStream(
            reminders: reminders,
            onTriggered: onTriggered,
            mode: _PowerMode.high,
          );
          return;
        }
        if (nearest > 2000 && _mode != _PowerMode.balanced) {
          await _restartStream(
            reminders: reminders,
            onTriggered: onTriggered,
            mode: _PowerMode.balanced,
          );
          return;
        }
      }

      for (final reminder in reminders.where((r) => !r.isDone)) {
        if (!_isInTimeWindow(now, reminder)) continue;
        final distance = _haversineDistanceMeters(
          position.latitude,
          position.longitude,
          reminder.latitude,
          reminder.longitude,
        );
        if (distance <= reminder.triggerDistanceMeters) {
          await onTriggered(reminder, distance);
        }
      }
    });
  }

  Future<void> stop() async {
    await _positionSub?.cancel();
    _positionSub = null;
  }

  bool _isInTimeWindow(DateTime now, Reminder reminder) {
    final start = reminder.timeWindowStart;
    final end = reminder.timeWindowEnd;
    if (start == null || end == null) return true;

    final nowMin = now.hour * 60 + now.minute;
    final startMin = start.hour * 60 + start.minute;
    final endMin = end.hour * 60 + end.minute;

    if (startMin == endMin) return true;
    if (startMin < endMin) {
      return nowMin >= startMin && nowMin <= endMin;
    }
    // wraps midnight, e.g. 22:00 -> 06:00
    return nowMin >= startMin || nowMin <= endMin;
  }

  double? _nearestDistanceMeters(
    double lat,
    double lon,
    List<Reminder> reminders,
  ) {
    if (reminders.isEmpty) return null;
    double best = double.infinity;
    for (final r in reminders) {
      final d = _haversineDistanceMeters(lat, lon, r.latitude, r.longitude);
      if (d < best) best = d;
    }
    return best.isFinite ? best : null;
  }

  double _haversineDistanceMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const r = 6371000.0;
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  double _degreesToRadians(double degrees) => degrees * pi / 180.0;
}

enum _PowerMode { high, balanced }
