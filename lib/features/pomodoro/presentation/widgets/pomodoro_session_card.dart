import 'package:flutter/material.dart';
import '../../domain/entities/pomodoro_session.dart';

class PomodoroSessionCard extends StatelessWidget {
  final PomodoroSession session;
  final VoidCallback? onTap;

  const PomodoroSessionCard({super.key, required this.session, this.onTap});

  @override
  Widget build(BuildContext context) {
    final duration = Duration(seconds: session.duration);
    final formattedTime = session.startTime.toString().split('.')[0];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: session.completed ? Colors.green : Colors.orange,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              session.completed ? Icons.check : Icons.hourglass_bottom,
              color: Colors.white,
            ),
          ),
        ),
        title: Text(
          session.taskId ?? 'No Task',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          'Duration: ${duration.inMinutes}m ${duration.inSeconds % 60}s',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Text(
          formattedTime.split(' ')[1],
          style: Theme.of(context).textTheme.bodySmall,
        ),
        onTap: onTap,
      ),
    );
  }
}
