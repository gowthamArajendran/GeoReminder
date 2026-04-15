import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'map_select_screen.dart';

enum ReminderContentMode { message, checklist }
enum ReminderTimeMode { anyTime, timeWindow }

class CreateReminderScreen extends StatefulWidget {
  const CreateReminderScreen({super.key});

  @override
  State<CreateReminderScreen> createState() => _CreateReminderScreenState();
}

class _CreateReminderScreenState extends State<CreateReminderScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<TextEditingController> _checklistControllers = [
    TextEditingController(),
  ];

  ReminderContentMode _contentMode = ReminderContentMode.message;
  ReminderTimeMode _timeMode = ReminderTimeMode.anyTime;
  TimeOfDay? _timeStart;
  TimeOfDay? _timeEnd;
  int _radiusMeters = 300;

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
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Reminder'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Reminder Type', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<ReminderContentMode>(
              segments: const [
                ButtonSegment(
                  value: ReminderContentMode.message,
                  label: Text('Message'),
                  icon: Icon(Icons.message_outlined),
                ),
                ButtonSegment(
                  value: ReminderContentMode.checklist,
                  label: Text('Checklist'),
                  icon: Icon(Icons.checklist),
                ),
              ],
              selected: {_contentMode},
              onSelectionChanged: (s) =>
                  setState(() => _contentMode = s.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                labelText: 'Title / Message',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            if (_contentMode == ReminderContentMode.checklist) ...[
              Text('Checklist Items', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              ..._buildChecklistFields(),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _addChecklistItem,
                  icon: const Icon(Icons.add),
                  label: const Text('Add item'),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Text('Time Trigger', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<ReminderTimeMode>(
              segments: const [
                ButtonSegment(
                  value: ReminderTimeMode.anyTime,
                  label: Text('Any time'),
                  icon: Icon(Icons.all_inclusive),
                ),
                ButtonSegment(
                  value: ReminderTimeMode.timeWindow,
                  label: Text('Time range'),
                  icon: Icon(Icons.schedule),
                ),
              ],
              selected: {_timeMode},
              onSelectionChanged: (s) =>
                  setState(() => _timeMode = s.first),
            ),
            const SizedBox(height: 12),
            if (_timeMode == ReminderTimeMode.timeWindow) ...[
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
              const SizedBox(height: 12),
            ],
            Text('Radius', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              value: _radiusMeters,
              items: const [
                DropdownMenuItem(value: 100, child: Text('100 meters')),
                DropdownMenuItem(value: 300, child: Text('300 meters')),
                DropdownMenuItem(value: 500, child: Text('500 meters')),
                DropdownMenuItem(value: 1000, child: Text('1 kilometer')),
              ],
              onChanged: (v) {
                if (v == null) return;
                setState(() => _radiusMeters = v);
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _goToMap,
              icon: const Icon(Icons.place_outlined),
              label: const Text('Mark location on map'),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _getChecklist() {
    return _checklistControllers
        .map((c) => c.text.trim())
        .where((t) => t.isNotEmpty)
        .toList();
  }

  void _goToMap() {
    final msg = _messageController.text.trim();
    if (msg.isEmpty) {
      _snack('Enter message/title');
      return;
    }
    if (_contentMode == ReminderContentMode.checklist &&
        _getChecklist().isEmpty) {
      _snack('Add at least 1 checklist item');
      return;
    }
    if (_timeMode == ReminderTimeMode.timeWindow &&
        (_timeStart == null || _timeEnd == null)) {
      _snack('Select start and end time');
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MapSelectScreen(
          title: msg,
          checklist: _contentMode == ReminderContentMode.checklist
              ? _getChecklist()
              : const [],
          timeStart: _timeMode == ReminderTimeMode.timeWindow ? _timeStart : null,
          timeEnd: _timeMode == ReminderTimeMode.timeWindow ? _timeEnd : null,
          radiusMeters: _radiusMeters,
        ),
      ),
    );
  }

  List<Widget> _buildChecklistFields() {
    final fields = <Widget>[];
    for (var i = 0; i < _checklistControllers.length; i++) {
      fields.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _checklistControllers[i],
                  decoration: InputDecoration(
                    labelText: 'Item ${i + 1}',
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

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

