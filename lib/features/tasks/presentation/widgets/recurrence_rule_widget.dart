import 'package:flutter/material.dart';
import '../../domain/entities/recurrence_rule.dart';

class RecurrenceRuleWidget extends StatefulWidget {
  final RecurrenceRule? initialRule;
  final ValueChanged<RecurrenceRule?> onChanged;

  const RecurrenceRuleWidget({
    Key? key,
    this.initialRule,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<RecurrenceRuleWidget> createState() => _RecurrenceRuleWidgetState();
}

class _RecurrenceRuleWidgetState extends State<RecurrenceRuleWidget> {
  late RecurrenceFrequency _frequency;
  late int _interval;
  late List<int> _daysOfWeek;
  DateTime? _endDate;
  int? _maxOccurrences;
  bool _isEnabled = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialRule != null) {
      _frequency = widget.initialRule!.frequency;
      _interval = widget.initialRule!.interval;
      _daysOfWeek = List.from(widget.initialRule!.daysOfWeek);
      _endDate = widget.initialRule!.endDate;
      _maxOccurrences = widget.initialRule!.maxOccurrences;
      _isEnabled = true;
    } else {
      _frequency = RecurrenceFrequency.daily;
      _interval = 1;
      _daysOfWeek = [];
      _isEnabled = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Repeat',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Switch(
                  value: _isEnabled,
                  onChanged: (value) {
                    setState(() => _isEnabled = value);
                    if (!value) {
                      widget.onChanged(null);
                    }
                  },
                ),
              ],
            ),
            if (_isEnabled) ...[
              const SizedBox(height: 16),
              _buildFrequencySelector(theme),
              const SizedBox(height: 16),
              _buildIntervalSelector(theme),
              if (_frequency == RecurrenceFrequency.weekly) ...[
                const SizedBox(height: 16),
                _buildDaysOfWeekSelector(theme),
              ],
              const SizedBox(height: 16),
              _buildEndConditionSelector(theme),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFrequencySelector(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Frequency', style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        SegmentedButton<RecurrenceFrequency>(
          segments: const [
            ButtonSegment(
              value: RecurrenceFrequency.daily,
              label: Text('Daily'),
            ),
            ButtonSegment(
              value: RecurrenceFrequency.weekly,
              label: Text('Weekly'),
            ),
            ButtonSegment(
              value: RecurrenceFrequency.monthly,
              label: Text('Monthly'),
            ),
            ButtonSegment(
              value: RecurrenceFrequency.yearly,
              label: Text('Yearly'),
            ),
          ],
          selected: {_frequency},
          onSelectionChanged: (selected) {
            setState(() {
              _frequency = selected.first;
              if (_frequency != RecurrenceFrequency.weekly) {
                _daysOfWeek = [];
              }
            });
            _updateRule();
          },
        ),
      ],
    );
  }

  Widget _buildIntervalSelector(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Every', style: theme.textTheme.labelMedium),
              const SizedBox(height: 8),
              TextField(
                decoration: InputDecoration(
                  hintText: 'Enter interval',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() => _interval = int.tryParse(value) ?? 1);
                  _updateRule();
                },
                controller: TextEditingController(text: _interval.toString()),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Unit', style: theme.textTheme.labelMedium),
              const SizedBox(height: 8),
              Text(
                _getFrequencyLabel(_frequency),
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDaysOfWeekSelector(ThemeData theme) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Days of week', style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: List.generate(
            7,
            (index) => FilterChip(
              label: Text(days[index]),
              selected: _daysOfWeek.contains(index),
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _daysOfWeek.add(index);
                  } else {
                    _daysOfWeek.remove(index);
                  }
                });
                _updateRule();
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEndConditionSelector(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('End condition', style: theme.textTheme.labelMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'never', label: Text('Never')),
                  ButtonSegment(value: 'date', label: Text('On date')),
                  ButtonSegment(value: 'count', label: Text('After X')),
                ],
                selected: {
                  _endDate != null
                      ? 'date'
                      : _maxOccurrences != null
                      ? 'count'
                      : 'never',
                },
                onSelectionChanged: (selected) {
                  setState(() {
                    final value = selected.first;
                    if (value == 'never') {
                      _endDate = null;
                      _maxOccurrences = null;
                    } else if (value == 'date') {
                      _endDate = DateTime.now().add(const Duration(days: 30));
                      _maxOccurrences = null;
                    } else {
                      _maxOccurrences = 5;
                      _endDate = null;
                    }
                  });
                  _updateRule();
                },
              ),
            ),
          ],
        ),
        if (_endDate != null) ...[
          const SizedBox(height: 12),
          TextButton(
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _endDate ?? DateTime.now(),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 3650)),
              );
              if (date != null) {
                setState(() => _endDate = date);
                _updateRule();
              }
            },
            child: Text(
              'End on: ${_endDate?.toString().split(' ')[0] ?? 'Select'}',
            ),
          ),
        ],
        if (_maxOccurrences != null) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Text('After', style: theme.textTheme.labelMedium),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Number of occurrences',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    setState(() => _maxOccurrences = int.tryParse(value));
                    _updateRule();
                  },
                  controller: TextEditingController(
                    text: _maxOccurrences?.toString() ?? '',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text('times', style: theme.textTheme.labelMedium),
            ],
          ),
        ],
      ],
    );
  }

  String _getFrequencyLabel(RecurrenceFrequency frequency) {
    switch (frequency) {
      case RecurrenceFrequency.daily:
        return 'day(s)';
      case RecurrenceFrequency.weekly:
        return 'week(s)';
      case RecurrenceFrequency.biweekly:
        return 'biweek(s)';
      case RecurrenceFrequency.monthly:
        return 'month(s)';
      case RecurrenceFrequency.yearly:
        return 'year(s)';
    }
  }

  void _updateRule() {
    if (!_isEnabled) {
      widget.onChanged(null);
      return;
    }

    final rule = RecurrenceRule(
      id: widget.initialRule?.id ?? '',
      taskId: widget.initialRule?.taskId ?? '',
      frequency: _frequency,
      interval: _interval,
      daysOfWeek: _daysOfWeek,
      endDate: _endDate,
      maxOccurrences: _maxOccurrences,
      createdAt: widget.initialRule?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    widget.onChanged(rule);
  }
}
