import 'package:flutter/material.dart';

class PomodoroControlsWidget extends StatelessWidget {
  final bool isRunning;
  final VoidCallback onPlayPressed;
  final VoidCallback onPausePressed;
  final VoidCallback onSkipPressed;
  final VoidCallback onResetPressed;

  const PomodoroControlsWidget({
    super.key,
    required this.isRunning,
    required this.onPlayPressed,
    required this.onPausePressed,
    required this.onSkipPressed,
    required this.onResetPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Reset button
        FloatingActionButton(
          mini: true,
          backgroundColor: Colors.grey,
          onPressed: onResetPressed,
          child: const Icon(Icons.refresh),
        ),
        // Play/Pause button
        FloatingActionButton(
          heroTag: 'play_pause',
          backgroundColor: Colors.blue,
          onPressed: isRunning ? onPausePressed : onPlayPressed,
          child: Icon(isRunning ? Icons.pause : Icons.play_arrow),
        ),
        // Skip button
        FloatingActionButton(
          mini: true,
          backgroundColor: Colors.orange,
          onPressed: onSkipPressed,
          child: const Icon(Icons.skip_next),
        ),
      ],
    );
  }
}
