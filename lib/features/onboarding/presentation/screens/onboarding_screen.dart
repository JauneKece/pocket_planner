import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Onboarding screen untuk first-time users
/// Menampilkan 4 slide yang menjelaskan fitur utama aplikasi
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  late PageController _pageController;
  int _currentPage = 0;
  late AnimationController _fabAnimationController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);
    if (mounted) {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: (page) {
              setState(() => _currentPage = page);
              _fabAnimationController.forward(from: 0);
            },
            children: [
              _buildPage(
                title: '📋 Tasks & Eisenhower Matrix',
                description:
                    'Organize your priorities effortlessly with Eisenhower Quadrants, categories, and due date reminders.',
                color: theme.colorScheme.primary,
                image: _buildTaskIcon(),
              ),
              _buildPage(
                title: '📅 Daily Schedule & Time Blocks',
                description:
                    'Plan your day hour-by-hour using interactive 24h timeline canvas and real-time conflict detection.',
                color: const Color(0xFF00897B),
                image: _buildScheduleIcon(),
              ),
              _buildPage(
                title: '⏱️ Pomodoro Focus Timer',
                description:
                    'Maximize productivity with customizable focus sessions, short/long breaks, and session completion tracking.',
                color: theme.colorScheme.secondary,
                image: _buildPomodoroIcon(),
              ),
              _buildPage(
                title: '📊 Productivity Analytics',
                description:
                    'Track completed tasks, focus duration, and overall time management progress with clear charts.',
                color: const Color(0xFF7C4DFF),
                image: _buildStatsIcon(),
              ),
            ],
          ),
          // Indicators
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  4,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: _currentPage == index ? 24 : 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: _currentPage == index
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline.withValues(alpha: 0.3),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Skip button
          Positioned(
            top: 16,
            right: 16,
            child: TextButton(
              onPressed: _completeOnboarding,
              child: Text(
                'Skip',
                style: TextStyle(color: theme.colorScheme.primary),
              ),
            ),
          ),
          // Next/Done button
          Positioned(
            bottom: 24,
            right: 24,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.5, end: 1).animate(
                CurvedAnimation(
                  parent: _fabAnimationController,
                  curve: Curves.elasticOut,
                ),
              ),
              child: FloatingActionButton(
                onPressed: _nextPage,
                child: Icon(
                  _currentPage == 3 ? Icons.check : Icons.arrow_forward,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage({
    required String title,
    required String description,
    required Color color,
    required Widget image,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 200, child: image),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              description,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                height: 1.5,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskIcon() {
    return Center(
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
        ),
        child: Icon(
          Icons.grid_view_rounded,
          size: 60,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildScheduleIcon() {
    return Center(
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF00897B).withValues(alpha: 0.2),
        ),
        child: const Icon(
          Icons.calendar_view_day_rounded,
          size: 60,
          color: Color(0xFF00897B),
        ),
      ),
    );
  }

  Widget _buildPomodoroIcon() {
    return Center(
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.2),
        ),
        child: Icon(
          Icons.timer_outlined,
          size: 60,
          color: Theme.of(context).colorScheme.secondary,
        ),
      ),
    );
  }

  Widget _buildStatsIcon() {
    return Center(
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF7C4DFF).withValues(alpha: 0.2),
        ),
        child: const Icon(
          Icons.analytics_outlined,
          size: 60,
          color: Color(0xFF7C4DFF),
        ),
      ),
    );
  }
}
