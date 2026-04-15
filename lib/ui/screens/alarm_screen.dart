import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AlarmScreenArgs {
  const AlarmScreenArgs({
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
}

class AlarmScreen extends StatelessWidget {
  const AlarmScreen({super.key, required this.args});

  final AlarmScreenArgs args;

  @override
  Widget build(BuildContext context) {
    final createdAt = DateTime.tryParse(args.createdAtIso) ?? DateTime.now();
    final createdStr =
        DateFormat('EEE, dd MMM yyyy • hh:mm a').format(createdAt);
    final distRounded = ((args.distanceMeters + 50) ~/ 100) * 100;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.notifications_active_rounded,
                    size: 62,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Location Reminder',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    args.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    args.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Created: $createdStr',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Distance now: ${args.distanceMeters}m  (≈ ${distRounded}m)\nRadius: ${args.radiusMeters}m',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('OK'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

