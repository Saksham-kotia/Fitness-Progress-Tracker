import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/database/database.dart';
import '../viewmodels/exercise_viewmodel.dart';
import '../../../../core/widgets/app_card.dart';

class ExerciseDetailScreen extends ConsumerWidget {
  final Exercise exercise;

  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, ref),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTags(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Instructions'),
                  const SizedBox(height: 12),
                  _buildInstructions(exercise.instructions ?? 'No instructions provided.'),
                  const SizedBox(height: 24),
                  _buildWorkoutInfo(),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Target Muscles'),
                  const SizedBox(height: 12),
                  _buildMuscleInfo(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, WidgetRef ref) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          exercise.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            shadows: [Shadow(color: Colors.black, blurRadius: 10)],
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              color: AppColors.card,
              child: const Center(
                child: Icon(Icons.fitness_center, size: 100, color: AppColors.textMuted),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(
            exercise.isFavorite ? Icons.favorite : Icons.favorite_border,
            color: exercise.isFavorite ? Colors.red : Colors.white,
          ),
          onPressed: () {
            ref.read(exerciseNotifierProvider.notifier).toggleFavorite(exercise.id, exercise.isFavorite);
          },
        ),
      ],
    );
  }

  Widget _buildTags() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildTag(exercise.equipment, Colors.blue),
        _buildTag(exercise.difficulty, Colors.orange),
        if (exercise.mechanics != null) _buildTag(exercise.mechanics!, Colors.green),
        if (exercise.forceType != null) _buildTag(exercise.forceType!, Colors.purple),
      ],
    );
  }

  Widget _buildTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(100)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
    );
  }

  Widget _buildInstructions(String instructions) {
    final steps = instructions.split('\n');
    return Column(
      children: steps.map((step) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('• ', style: TextStyle(color: AppColors.primary, fontSize: 18, fontWeight: FontWeight.bold)),
            Expanded(child: Text(step, style: const TextStyle(color: AppColors.textSecondary, height: 1.5))),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildWorkoutInfo() {
    return Row(
      children: [
        Expanded(child: _buildInfoItem('Sets', '${exercise.recommendedSets}', Icons.layers)),
        Expanded(child: _buildInfoItem('Reps', '${exercise.recommendedReps}', Icons.repeat)),
        Expanded(child: _buildInfoItem('Rest', '${exercise.restTimeSec}s', Icons.timer)),
      ],
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return AppCard(
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildMuscleInfo() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMuscleRow('Primary', exercise.primaryMuscle),
          if (exercise.secondaryMuscles != null && exercise.secondaryMuscles != 'None') ...[
            const Divider(),
            _buildMuscleRow('Secondary', exercise.secondaryMuscles!),
          ],
        ],
      ),
    );
  }

  Widget _buildMuscleRow(String label, String muscle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(muscle, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary)),
        ],
      ),
    );
  }
}
