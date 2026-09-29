import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/habit.dart';
import '../bloc/habit_bloc.dart';
import '../bloc/habit_event.dart';
import '../bloc/habit_state.dart';

class AddEditHabitScreen extends StatefulWidget {
  final Habit? habit;

  const AddEditHabitScreen({super.key, this.habit});

  @override
  State<AddEditHabitScreen> createState() => _AddEditHabitScreenState();
}

class _AddEditHabitScreenState extends State<AddEditHabitScreen> {
  late TextEditingController nameController;
  late TextEditingController descriptionController;
  late String selectedFrequency;
  late int selectedColor;
  late String selectedIcon;
  TimeOfDay? _selectedReminderTime;
  final List<String> frequencyOptions = ['daily', 'weekly'];
  final List<int> colorOptions = [
    0xFFE91E63, // Pink
    0xFF9C27B0, // Purple
    0xFF3F51B5, // Indigo
    0xFF2196F3, // Blue
    0xFF03A9F4, // Light Blue
    0xFF00BCD4, // Cyan
    0xFF009688, // Teal
    0xFF4CAF50, // Green
    0xFF8BC34A, // Light Green
    0xFFCDDC39, // Lime
    0xFFFFEB3B, // Yellow
    0xFFFFC107, // Amber
    0xFFFF9800, // Orange
    0xFFFF5722, // Deep Orange
  ];
  final List<String> iconOptions = [
    '🎯',
    '📚',
    '🏃',
    '🧘',
    '💪',
    '🥗',
    '💧',
    '😴',
    '🧠',
    '📝',
    '🎵',
    '🚴',
  ];

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    nameController = TextEditingController(text: habit?.name ?? '');
    descriptionController = TextEditingController(
      text: habit?.description ?? '',
    );
    selectedFrequency = habit?.frequency ?? 'daily';
    selectedColor = habit?.color ?? colorOptions[0];
    selectedIcon = habit?.icon ?? iconOptions[0];
    // Parse existing reminder time
    if (habit?.reminderTime != null) {
      final parts = habit!.reminderTime!.split(':');
      if (parts.length == 2) {
        _selectedReminderTime = TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 8,
          minute: int.tryParse(parts[1]) ?? 0,
        );
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.habit == null ? 'New Habit' : 'Edit Habit'),
        elevation: 0,
      ),
      body: BlocListener<HabitBloc, HabitState>(
        listener: (context, state) {
          if (state is HabitSuccess) {
            Navigator.pop(context);
          } else if (state is HabitError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Habit name
              const Text(
                'Habit Name',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  hintText: 'e.g., Morning Exercise',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Description
              const Text(
                'Description (Optional)',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Add details about your habit',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Frequency
              const Text(
                'Frequency',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: frequencyOptions
                    .map(
                      (f) => ButtonSegment<String>(
                        value: f,
                        label: Text(f[0].toUpperCase() + f.substring(1)),
                      ),
                    )
                    .toList(),
                selected: {selectedFrequency},
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    selectedFrequency = newSelection.first;
                  });
                },
              ),
              const SizedBox(height: 24),

              // Color Selection
              const Text(
                'Color',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: colorOptions.map((color) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedColor = color;
                      });
                    },
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Color(color),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selectedColor == color
                              ? Colors.white
                              : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: selectedColor == color
                            ? [
                                BoxShadow(
                                  color: Color(color).withValues(alpha: 0.5),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ]
                            : [],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Icon Selection
              const Text(
                'Icon',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: iconOptions.map((icon) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedIcon = icon;
                      });
                    },
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: selectedIcon == icon
                            ? Color(selectedColor).withValues(alpha: 0.2)
                            : Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: selectedIcon == icon
                              ? Color(selectedColor)
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(icon, style: const TextStyle(fontSize: 24)),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),

              // Reminder Time Section
              const Text(
                'Daily Reminder',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickReminderTime,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.notifications_active_outlined,
                        color: _selectedReminderTime != null
                            ? Color(selectedColor)
                            : Colors.grey,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _selectedReminderTime != null
                              ? 'Remind me at ${_selectedReminderTime!.format(context)}'
                              : 'No reminder set (tap to add)',
                          style: TextStyle(
                            color: _selectedReminderTime != null
                                ? null
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                      if (_selectedReminderTime != null)
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () =>
                              setState(() => _selectedReminderTime = null),
                          tooltip: 'Remove reminder',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveHabit,
                  child: const Text('Save Habit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveHabit() {
    if (nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a habit name'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Convert TimeOfDay? to "HH:mm" string
    String? reminderTimeStr;
    if (_selectedReminderTime != null) {
      final h = _selectedReminderTime!.hour.toString().padLeft(2, '0');
      final m = _selectedReminderTime!.minute.toString().padLeft(2, '0');
      reminderTimeStr = '$h:$m';
    }

    final habit = Habit(
      id: widget.habit?.id ?? const Uuid().v4(),
      name: nameController.text,
      description: descriptionController.text.isEmpty
          ? null
          : descriptionController.text,
      frequency: selectedFrequency,
      target: 1,
      color: selectedColor,
      icon: selectedIcon,
      active: true,
      createdAt: widget.habit?.createdAt ?? DateTime.now(),
      reminderTime: reminderTimeStr,
    );

    if (widget.habit == null) {
      context.read<HabitBloc>().add(CreateHabitEvent(habit));
    } else {
      context.read<HabitBloc>().add(UpdateHabitEvent(habit));
    }
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedReminderTime ?? const TimeOfDay(hour: 8, minute: 0),
      helpText: 'Set daily reminder time',
    );
    if (picked != null) {
      setState(() => _selectedReminderTime = picked);
    }
  }
}
