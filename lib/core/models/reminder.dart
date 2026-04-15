import 'dart:convert';

import 'package:flutter/material.dart';

class Reminder {
  const Reminder({
    required this.id,
    required this.message,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    this.checklist = const [],
    this.timeWindowStart,
    this.timeWindowEnd,
    this.triggeredAt,
    this.triggerDistanceMeters = 300,
    this.isTriggered = false,
    this.isDone = false,
  });

  final int? id;
  final String message;
  final double latitude;
  final double longitude;
  final DateTime createdAt;
  final List<String> checklist;
  final TimeOfDay? timeWindowStart;
  final TimeOfDay? timeWindowEnd;
  final DateTime? triggeredAt;
  final int triggerDistanceMeters;
  final bool isTriggered;
  final bool isDone;

  Reminder copyWith({
    int? id,
    String? message,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
    List<String>? checklist,
    TimeOfDay? timeWindowStart,
    TimeOfDay? timeWindowEnd,
    DateTime? triggeredAt,
    int? triggerDistanceMeters,
    bool? isTriggered,
    bool? isDone,
  }) {
    return Reminder(
      id: id ?? this.id,
      message: message ?? this.message,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt ?? this.createdAt,
      checklist: checklist ?? this.checklist,
      timeWindowStart: timeWindowStart ?? this.timeWindowStart,
      timeWindowEnd: timeWindowEnd ?? this.timeWindowEnd,
      triggeredAt: triggeredAt ?? this.triggeredAt,
      triggerDistanceMeters:
          triggerDistanceMeters ?? this.triggerDistanceMeters,
      isTriggered: isTriggered ?? this.isTriggered,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'message': message,
      'time': createdAt.toIso8601String(),
      'location': '$latitude,$longitude',
      'checklist_json': jsonEncode(checklist),
      'time_start_min': timeWindowStart == null ? null : _toMinutes(timeWindowStart!),
      'time_end_min': timeWindowEnd == null ? null : _toMinutes(timeWindowEnd!),
      'triggered_at': triggeredAt?.toIso8601String(),
      'trigger_distance': triggerDistanceMeters,
      'is_triggered': isTriggered ? 1 : 0,
      'is_done': isDone ? 1 : 0,
    };
  }

  static Reminder fromMap(Map<String, dynamic> map) {
    final location = (map['location'] as String).split(',');
    final checklistJson = map['checklist_json'] as String?;
    final checklist = checklistJson == null
        ? <String>[]
        : (jsonDecode(checklistJson) as List).map((e) => e.toString()).toList();
    final startMin = map['time_start_min'] as int?;
    final endMin = map['time_end_min'] as int?;
    return Reminder(
      id: map['id'] as int?,
      message: map['message'] as String,
      createdAt: DateTime.parse(map['time'] as String),
      latitude: double.parse(location[0]),
      longitude: double.parse(location[1]),
      checklist: checklist,
      timeWindowStart: startMin == null ? null : _fromMinutes(startMin),
      timeWindowEnd: endMin == null ? null : _fromMinutes(endMin),
      triggeredAt: map['triggered_at'] == null
          ? null
          : DateTime.parse(map['triggered_at'] as String),
      triggerDistanceMeters: map['trigger_distance'] as int? ?? 300,
      isTriggered: (map['is_triggered'] as int? ?? 0) == 1,
      isDone: (map['is_done'] as int? ?? 0) == 1,
    );
  }

  static int _toMinutes(TimeOfDay t) => t.hour * 60 + t.minute;
  static TimeOfDay _fromMinutes(int minutes) =>
      TimeOfDay(hour: (minutes ~/ 60) % 24, minute: minutes % 60);
}
