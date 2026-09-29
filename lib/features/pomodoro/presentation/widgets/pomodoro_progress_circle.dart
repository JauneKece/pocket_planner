import 'package:flutter/material.dart';

class PomodoroProgressCircle extends StatelessWidget {
  final int remainingSeconds;
  final int totalSeconds;
  final String phase;
  final VoidCallback? onTap;

  const PomodoroProgressCircle({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.phase,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalSeconds > 0 ? remainingSeconds / totalSeconds : 0.0;
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background circle
          Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              color: _getPhaseColor(context, phase).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
          ),
          // Progress circle
          SizedBox(
            width: 250,
            height: 250,
            child: CustomPaint(
              painter: _ProgressCirclePainter(
                progress: progress,
                color: _getPhaseColor(context, phase),
              ),
            ),
          ),
          // Timer text
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$minutes:${seconds.toString().padLeft(2, '0')}',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _getPhaseColor(context, phase),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                phase,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: _getPhaseColor(context, phase),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getPhaseColor(BuildContext context, String phase) {
    if (phase == 'Work') {
      return Colors.red;
    } else if (phase.contains('Break')) {
      return Colors.green;
    }
    return Theme.of(context).primaryColor;
  }
}

class _ProgressCirclePainter extends CustomPainter {
  final double progress;
  final Color color;

  _ProgressCirclePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background circle
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    // Progress arc
    final angle = (progress * 360 * 3.14159 / 180);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.14159 / 2,
      angle,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ProgressCirclePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
