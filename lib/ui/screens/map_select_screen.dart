import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../providers/reminder_provider.dart';
import '../../providers/theme_provider.dart';

class MapSelectScreen extends StatefulWidget {
  const MapSelectScreen({
    super.key,
    required this.title,
    required this.checklist,
    required this.timeStart,
    required this.timeEnd,
    required this.radiusMeters,
  });

  final String title;
  final List<String> checklist;
  final TimeOfDay? timeStart;
  final TimeOfDay? timeEnd;
  final int radiusMeters;

  @override
  State<MapSelectScreen> createState() => _MapSelectScreenState();
}

class _MapSelectScreenState extends State<MapSelectScreen> {
  final MapController _mapController = MapController();
  LatLng? _selectedPoint;
  LatLng? _currentPoint;
  bool _locating = false;

  @override
  Widget build(BuildContext context) {
    final reminderProvider = context.watch<ReminderProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Location'),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(13.0827, 80.2707),
              initialZoom: 13,
              onTap: (_, latLng) => setState(() => _selectedPoint = latLng),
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
              CircleLayer(
                circles: [
                  if (_selectedPoint != null)
                    CircleMarker(
                      point: _selectedPoint!,
                      radius: widget.radiusMeters.toDouble(),
                      useRadiusInMeter: true,
                      color: Colors.redAccent.withValues(alpha: 0.18),
                      borderColor: Colors.redAccent.withValues(alpha: 0.65),
                      borderStrokeWidth: 2,
                    ),
                ],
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
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _selectedPoint == null
                            ? 'Tap map to mark destination'
                            : 'Marked: ${_selectedPoint!.latitude.toStringAsFixed(5)}, ${_selectedPoint!.longitude.toStringAsFixed(5)}',
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed:
                                  _selectedPoint == null ? null : _saveReminder,
                              child: const Text('Save Reminder'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: reminderProvider.isMonitoring
                                  ? reminderProvider.stopMonitoring
                                  : reminderProvider.startMonitoring,
                              child: Text(
                                reminderProvider.isMonitoring
                                    ? 'Stop Monitoring'
                                    : 'Start Monitoring',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveReminder() async {
    final p = _selectedPoint;
    if (p == null) return;
    await context.read<ReminderProvider>().addReminder(
          message: widget.title,
          latitude: p.latitude,
          longitude: p.longitude,
          checklist: widget.checklist,
          timeStart: widget.timeStart,
          timeEnd: widget.timeEnd,
          radiusMeters: widget.radiusMeters,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reminder saved. Tap Start Monitoring.')),
    );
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
      setState(() => _currentPoint = current);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }
}

