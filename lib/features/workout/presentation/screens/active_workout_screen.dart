import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../viewmodels/workout_session_viewmodel.dart';
import '../viewmodels/exercise_viewmodel.dart'; // Import this
import '../../../../core/database/database.dart' as db;

class ActiveWorkoutScreen extends ConsumerWidget {
  const ActiveWorkoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workoutState = ref.watch(workoutSessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Workout'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await ref.read(workoutSessionProvider.notifier).finishWorkout();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('FINISH', style: TextStyle(color: AppColors.secondary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: workoutState.exercises.isEmpty
          ? const Center(child: Text('Add an exercise to get started'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: workoutState.exercises.length,
              itemBuilder: (context, exIndex) {
                final exWithLogs = workoutState.exercises[exIndex];
                return _buildExerciseCard(context, ref, exIndex, exWithLogs);
              },
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton(
            onPressed: () {
              _showExercisePicker(context, ref);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.surface,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('ADD EXERCISE'),
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseCard(BuildContext context, WidgetRef ref, int exIndex, ExerciseWithLogs exWithLogs) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              exWithLogs.exercise.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
          ),
          const Divider(height: 1),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: exWithLogs.sets.length,
            itemBuilder: (context, setIndex) {
              final set = exWithLogs.sets[setIndex];
              return _buildSetRow(ref, exIndex, setIndex, set);
            },
          ),
          TextButton.icon(
            onPressed: () => ref.read(workoutSessionProvider.notifier).addSet(exIndex),
            icon: const Icon(Icons.add, size: 20),
            label: const Text('ADD SET'),
          ),
        ],
      ),
    );
  }

  Widget _buildSetRow(WidgetRef ref, int exIndex, int setIndex, db.WorkoutSet set) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: AppColors.surface,
            child: Text('${setIndex + 1}', style: const TextStyle(fontSize: 12)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(suffixText: 'kg', isDense: true),
              onChanged: (val) {
                final weight = double.tryParse(val) ?? 0;
                ref.read(workoutSessionProvider.notifier).updateSet(
                  exIndex, setIndex, set.copyWith(weight: weight)
                );
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(suffixText: 'reps', isDense: true),
              onChanged: (val) {
                final reps = int.tryParse(val) ?? 0;
                ref.read(workoutSessionProvider.notifier).updateSet(
                  exIndex, setIndex, set.copyWith(reps: reps)
                );
              },
            ),
          ),
          const SizedBox(width: 16),
          Checkbox(
            value: set.isCompleted,
            onChanged: (val) {
              ref.read(workoutSessionProvider.notifier).updateSet(
                exIndex, setIndex, set.copyWith(isCompleted: val ?? false)
              );
            },
            activeColor: AppColors.secondary,
          ),
        ],
      ),
    );
  }

  void _showExercisePicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final exercisesAsync = ref.watch(exerciseListProvider);
          return exercisesAsync.when(
            data: (exercises) => ListView.builder(
              itemCount: exercises.length,
              itemBuilder: (context, index) => ListTile(
                title: Text(exercises[index].name),
                onTap: () {
                  ref.read(workoutSessionProvider.notifier).addExercise(exercises[index]);
                  Navigator.pop(context);
                },
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Text('Error: $err'),
          );
        },
      ),
    );
  }
}
