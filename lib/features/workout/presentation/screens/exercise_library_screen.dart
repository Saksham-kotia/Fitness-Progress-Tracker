import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../viewmodels/exercise_viewmodel.dart';
import 'package:go_router/go_router.dart';

class ExerciseLibraryScreen extends ConsumerWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final categoriesAsync = ref.watch(categoryListProvider);
    final exercisesAsync = ref.watch(filteredExerciseListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(selectedCategory ?? 'Exercise Library'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // Open filter bottom sheet
            },
          ),
        ],
        leading: selectedCategory != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => ref.read(selectedCategoryProvider.notifier).state = null,
              )
            : null,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              onChanged: (value) => ref.read(exerciseSearchQueryProvider.notifier).state = value,
              decoration: InputDecoration(
                hintText: 'Search exercises...',
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: selectedCategory == null && ref.watch(exerciseSearchQueryProvider).isEmpty
          ? _buildCategoryGrid(context, ref, categoriesAsync)
          : _buildExerciseList(context, ref, exercisesAsync),
    );
  }

  Widget _buildCategoryGrid(BuildContext context, WidgetRef ref, AsyncValue<List<ExerciseCategory>> categoriesAsync) {
    return categoriesAsync.when(
      data: (categories) => GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.4,
        ),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          return _buildCategoryCard(context, ref, cat);
        },
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildCategoryCard(BuildContext context, WidgetRef ref, ExerciseCategory cat) {
    final icon = _getIconForCategory(cat.name);
    return AppCard(
      onTap: () => ref.read(selectedCategoryProvider.notifier).state = cat.name,
      padding: EdgeInsets.zero,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withAlpha(50),
              AppColors.surface,
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(
              cat.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              '${cat.count} Exercises',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseList(BuildContext context, WidgetRef ref, AsyncValue<List<dynamic>> exercisesAsync) {
    return exercisesAsync.when(
      data: (exercises) => ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: exercises.length,
        itemBuilder: (context, index) {
          final exercise = exercises[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.surface,
              child: Text(_getIconForCategory(_mapMuscleToCategory(exercise.primaryMuscle))),
            ),
            title: Text(exercise.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${exercise.equipment} • ${exercise.primaryMuscle}'),
            trailing: IconButton(
              icon: Icon(
                exercise.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: exercise.isFavorite ? Colors.red : AppColors.textSecondary,
              ),
              onPressed: () {
                ref.read(exerciseNotifierProvider.notifier).toggleFavorite(exercise.id, exercise.isFavorite);
              },
            ),
            onTap: () {
              context.push('/exercise-detail', extra: exercise);
            },
          );
        },
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error: $err')),
    );
  }

  String _getIconForCategory(String name) {
    switch (name) {
      case 'Chest': return '💪';
      case 'Back': return '🏋️';
      case 'Shoulders': return '🔥';
      case 'Arms': return '💥';
      case 'Legs': return '🦵';
      case 'Abs & Core': return '🧘';
      case 'Cardio': return '❤️';
      default: return '⚡';
    }
  }

  // Duplicate mapping for local UI logic if needed or use from ViewModel
  String _mapMuscleToCategory(String muscle) {
    final chest = ['Chest'];
    final back = ['Back', 'Lower Back', 'Traps'];
    final shoulders = ['Shoulders'];
    final arms = ['Biceps', 'Triceps', 'Forearms'];
    final legs = ['Quadriceps', 'Hamstrings', 'Glutes', 'Calves'];
    if (chest.contains(muscle)) return 'Chest';
    if (back.contains(muscle)) return 'Back';
    if (shoulders.contains(muscle)) return 'Shoulders';
    if (arms.contains(muscle)) return 'Arms';
    if (legs.contains(muscle)) return 'Legs';
    return 'Abs & Core';
  }
}
