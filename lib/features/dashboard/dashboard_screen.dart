import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../workout/presentation/viewmodels/workout_session_viewmodel.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome Back!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Let's crush your goals today.",
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'Workouts',
                    '12',
                    Icons.fitness_center,
                    AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildMetricCard(
                    'Streak',
                    '5 Days',
                    Icons.local_fire_department,
                    AppColors.tertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              onTap: () => context.push('/exercises'),
              child: const Row(
                children: [
                  Icon(Icons.library_books, color: AppColors.primary),
                  SizedBox(width: 16),
                  Text(
                    'Exercise Library',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  Spacer(),
                  Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              onTap: () {
                ref.read(workoutSessionProvider.notifier).startEmptyWorkout();
                context.push('/active-workout');
              },
              child: const Row(
                children: [
                  Icon(Icons.add_circle_outline, color: AppColors.primary),
                  SizedBox(width: 16),
                  Text(
                    'Start Empty Workout',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  Spacer(),
                  Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              onTap: () => context.push('/progress'),
              child: const Row(
                children: [
                  Icon(Icons.bar_chart, color: AppColors.tertiary),
                  SizedBox(width: 16),
                  Text(
                    'View Progress',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  Spacer(),
                  Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              onTap: () => context.push('/nutrition'),
              child: const Row(
                children: [
                  Icon(Icons.restaurant, color: AppColors.secondary),
                  SizedBox(width: 16),
                  Text(
                    'Nutrition Log',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  Spacer(),
                  Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              onTap: () => context.push('/history'),
              child: const Row(
                children: [
                  Icon(Icons.calendar_month, color: AppColors.info),
                  SizedBox(width: 16),
                  Text(
                    'Workout History',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  Spacer(),
                  Icon(Icons.chevron_right, color: AppColors.textSecondary),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ref.read(workoutSessionProvider.notifier).startEmptyWorkout();
          context.push('/active-workout');
        },
        label: const Text('START WORKOUT'),
        icon: const Icon(Icons.play_arrow),
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon, Color color) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
