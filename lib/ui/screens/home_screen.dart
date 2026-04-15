import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/models/reminder.dart';
import '../../providers/reminder_provider.dart';
import '../../providers/theme_provider.dart';
import '../widgets/glass_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<TextEditingController> _checklistControllers = [
    TextEditingController(),
  ];
  final MapController _mapController = MapController();
  LatLng? _selectedPoint;
  LatLng? _currentPoint;
  bool _locating = false;
  bool _alertDialogOpen = false;
  TimeOfDay? _timeStart;
  TimeOfDay? _timeEnd;
  int _radiusMeters = 300;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReminderProvider>().loadReminders();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    for (final c in _checklistControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reminderProvider = context.watch<ReminderProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final textTheme = Theme.of(context).textTheme;

    final pendingAlert = reminderProvider.pendingAlert;
    if (pendingAlert != null && !_alertDialogOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showFullScreenAlert(pendingAlert.message);
      });
    }

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(13.0827, 80.2707),
              initialZoom: 13,
              onTap: (_, latLng) {
                setState(() => _selectedPoint = latLng);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: themeProvider.themeMode == ThemeMode.dark
                    ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
                    : 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.georeminder.app',
                maxZoom: 20,
              ),
              MarkerLayer(
                markers: [
                  if (_currentPoint != null)
                    Marker(
                      width: 22,
                      height: 22,
                      point: _currentPoint!,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.blue,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                      ),
                    ),
                  if (_selectedPoint != null)
                    Marker(
                      width: 48,
                      height: 48,
                      point: _selectedPoint!,
                      child: const Icon(
                        Icons.location_on_rounded,
                        size: 46,
                        color: Colors.redAccent,
                      ),
                    ),
                ],
              ),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  GlassCard(
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                          child: Image.asset(
                            'assets/app_logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'GeoReminder',
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _openSettings(context),
                          icon: const Icon(Icons.settings),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedPoint == null
                              ? 'Tap map to select destination'
                              : 'Selected: ${_selectedPoint!.latitude.toStringAsFixed(5)}, ${_selectedPoint!.longitude.toStringAsFixed(5)}',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _messageController,
                          decoration: const InputDecoration(
                            hintText: 'Reminder message',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text('Checklist', style: textTheme.titleSmall),
                        const SizedBox(height: 6),
                        ..._buildChecklistFields(),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: _addChecklistItem,
                            icon: const Icon(Icons.add),
                            label: const Text('Add item'),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pickTime(isStart: true),
                                icon: const Icon(Icons.schedule),
                                label: Text(
                                  _timeStart == null
                                      ? 'Start time'
                                      : _timeStart!.format(context),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pickTime(isStart: false),
                                icon: const Icon(Icons.schedule),
                                label: Text(
                                  _timeEnd == null
                                      ? 'End time'
                                      : _timeEnd!.format(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          value: _radiusMeters,
                          items: const [
                            DropdownMenuItem(value: 100, child: Text('Radius: 100m')),
                            DropdownMenuItem(value: 300, child: Text('Radius: 300m')),
                            DropdownMenuItem(value: 500, child: Text('Radius: 500m')),
                            DropdownMenuItem(value: 1000, child: Text('Radius: 1km')),
                          ],
                          onChanged: (v) {
                            if (v == null) return;
                            setState(() => _radiusMeters = v);
                          },
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _selectedPoint == null
                                    ? null
                                    : () => _saveReminder(context),
                                icon: const Icon(Icons.add_alert_rounded),
                                label: const Text('Save Reminder'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: reminderProvider.isMonitoring
                                    ? reminderProvider.stopMonitoring
                                    : reminderProvider.startMonitoring,
                                icon: Icon(
                                  reminderProvider.isMonitoring
                                      ? Icons.pause_circle
                                      : Icons.play_circle_fill_rounded,
                                ),
                                label: Text(
                                  reminderProvider.isMonitoring
                                      ? 'Stop Monitor'
                                      : 'Start Monitor',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton(
              heroTag: 'current_location',
              onPressed: _locating ? null : _goToCurrentLocation,
              child: _locating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveReminder(BuildContext context) async {
    final point = _selectedPoint;
    final message = _messageController.text.trim();
    if (point == null || message.isEmpty) return;

    final checklist = _checklistControllers
        .map((c) => c.text.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    await context.read<ReminderProvider>().addReminder(
          message: message,
          latitude: point.latitude,
          longitude: point.longitude,
          checklist: checklist,
          timeStart: _timeStart,
          timeEnd: _timeEnd,
          radiusMeters: _radiusMeters,
        );

    if (!mounted) return;
    _messageController.clear();
    for (final c in _checklistControllers) {
      c.clear();
    }
    setState(() {
      _timeStart = null;
      _timeEnd = null;
      _radiusMeters = 300;
      _selectedPoint = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Location reminder saved')),
    );
  }

  List<Widget> _buildChecklistFields() {
    final fields = <Widget>[];
    for (var i = 0; i < _checklistControllers.length; i++) {
      fields.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _checklistControllers[i],
                  decoration: InputDecoration(
                    hintText: 'Item ${i + 1}',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _checklistControllers.length <= 1
                    ? null
                    : () => _removeChecklistItem(i),
                icon: const Icon(Icons.remove_circle_outline),
              ),
            ],
          ),
        ),
      );
    }
    return fields;
  }

  void _addChecklistItem() {
    setState(() => _checklistControllers.add(TextEditingController()));
  }

  void _removeChecklistItem(int index) {
    setState(() {
      final c = _checklistControllers.removeAt(index);
      c.dispose();
    });
  }

  Future<void> _pickTime({required bool isStart}) async {
    final initial = isStart ? (_timeStart ?? TimeOfDay.now()) : (_timeEnd ?? TimeOfDay.now());
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _timeStart = picked;
      } else {
        _timeEnd = picked;
      }
    });
  }

  Future<void> _goToCurrentLocation() async {
    setState(() => _locating = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enable location service')),
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission denied')),
        );
        return;
      }

      final pos = await Geolocator.getCurrentPosition();
      final current = LatLng(pos.latitude, pos.longitude);
      _mapController.move(current, 16);
      setState(() {
        _currentPoint = current;
      });
    } finally {
      if (mounted) {
        setState(() => _locating = false);
      }
    }
  }

  Future<void> _openSettings(BuildContext context) async {
    final themeProvider = context.read<ThemeProvider>();
    final reminderProvider = context.read<ReminderProvider>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setLocalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Settings',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      title: const Text('Dark mode'),
                      value: themeProvider.themeMode == ThemeMode.dark,
                      onChanged: (_) {
                        themeProvider.toggleTheme();
                        setLocalState(() {});
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Sound alerts'),
                      value: themeProvider.soundEnabled,
                      onChanged: (_) {
                        themeProvider.toggleSound();
                        setLocalState(() {});
                      },
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Reminder History',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 220,
                      child: reminderProvider.reminders.isEmpty
                          ? const Center(
                              child: Text('No reminders yet.'),
                            )
                          : ListView.separated(
                              itemCount: reminderProvider.reminders.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 10),
                              itemBuilder: (context, index) {
                                final item = reminderProvider.reminders[index];
                                return ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    item.message,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    '${item.latitude.toStringAsFixed(4)}, ${item.longitude.toStringAsFixed(4)}',
                                  ),
                                  trailing: Icon(
                                    item.isTriggered
                                        ? Icons.check_circle
                                        : Icons.radio_button_unchecked,
                                    color: item.isTriggered
                                        ? Colors.green
                                        : Colors.orange,
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showFullScreenAlert(String message) async {
    if (!mounted || _alertDialogOpen) return;
    _alertDialogOpen = true;
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Reminder Alert',
      pageBuilder: (_, __, ___) {
        return Material(
          color: Colors.black.withValues(alpha: 0.8),
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.notifications_active_rounded,
                        size: 52,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Reminder Reached',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 18),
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
      },
    );
    if (mounted) {
      context.read<ReminderProvider>().clearPendingAlert();
    }
    _alertDialogOpen = false;
  }
}
