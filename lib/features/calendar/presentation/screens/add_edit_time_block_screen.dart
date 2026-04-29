import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/time_block.dart';
import '../bloc/calendar_bloc.dart';

class AddEditTimeBlockScreen extends StatefulWidget {
  final TimeBlock? block;
  final DateTime? initialDate;

  const AddEditTimeBlockScreen({Key? key, this.block, this.initialDate})
    : super(key: key);

  @override
  State<AddEditTimeBlockScreen> createState() => _AddEditTimeBlockScreenState();
}

class _AddEditTimeBlockScreenState extends State<AddEditTimeBlockScreen> {
  late TextEditingController _titleController;
  late TextEditingController _noteController;
  late DateTime _startTime;
  late DateTime _endTime;
  late int _color;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.block?.title ?? '');
    _noteController = TextEditingController(text: widget.block?.note ?? '');

    final now = DateTime.now();
    final today = widget.initialDate ?? now;
    final normalizedToday = DateTime(today.year, today.month, today.day);

    if (widget.block != null) {
      _startTime = widget.block!.startTime;
      _endTime = widget.block!.endTime;
      _color = widget.block!.color ?? 0xFF6366F1;
    } else {
      // Set default: 9:00 AM to 10:00 AM on the selected date
      _startTime = DateTime(
        normalizedToday.year,
        normalizedToday.month,
        normalizedToday.day,
        9,
        0,
        0,
        0,
      );
      _endTime = DateTime(
        normalizedToday.year,
        normalizedToday.month,
        normalizedToday.day,
        10,
        0,
        0,
        0,
      );
      _color = 0xFF6366F1;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(bool isStart) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(isStart ? _startTime : _endTime),
    );

    if (time != null) {
      setState(() {
        if (isStart) {
          // Preserve the date, only update time
          _startTime = DateTime(
            _startTime.year,
            _startTime.month,
            _startTime.day,
            time.hour,
            time.minute,
            0,
            0,
          );
          // Ensure end time is not before start time
          if (_endTime.isBefore(_startTime)) {
            _endTime = _startTime.add(const Duration(hours: 1));
          }
        } else {
          // Preserve the date, only update time
          _endTime = DateTime(
            _endTime.year,
            _endTime.month,
            _endTime.day,
            time.hour,
            time.minute,
            0,
            0,
          );
          // Ensure end time is after start time
          if (_endTime.isBefore(_startTime)) {
            _endTime = _startTime.add(const Duration(hours: 1));
          }
        }
      });
    }
  }

  void _saveTimeBlock() {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a title'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    if (_startTime.isAfter(_endTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Start time must be before end time'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    if (_startTime.isAtSameMomentAs(_endTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Start and end time must be different'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final timeBlock = TimeBlock(
      id: widget.block?.id ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      startTime: _startTime,
      endTime: _endTime,
      color: _color,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );

    if (widget.block != null) {
      context.read<CalendarBloc>().add(UpdateTimeBlockEvent(timeBlock));
    } else {
      context.read<CalendarBloc>().add(CreateTimeBlockEvent(timeBlock));
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.block != null ? 'Edit Time Block' : 'New Time Block',
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Block title',
                  labelText: 'Title',
                ),
              ),
              const SizedBox(height: 16),

              // Start Time
              Text(
                'Start Time',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => _selectTime(true),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const Icon(Icons.access_time),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // End Time
              Text('End Time', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => _selectTime(false),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const Icon(Icons.access_time),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Note
              TextField(
                controller: _noteController,
                decoration: const InputDecoration(
                  hintText: 'Add a note (optional)',
                  labelText: 'Note',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveTimeBlock,
                  child: const Text('Save Time Block'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
