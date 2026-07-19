import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/database.dart';
import '../../../../core/di/providers.dart';
import '../../data/exercise_repository_impl.dart';
import '../../domain/exercise_repository.dart';

final exerciseRepositoryProvider = Provider<ExerciseRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return ExerciseRepositoryImpl(db);
});

final exerciseListProvider = FutureProvider<List<Exercise>>((ref) async {
  final repository = ref.watch(exerciseRepositoryProvider);
  await repository.seedInitialData();
  return repository.getAllExercises();
});

final exerciseSearchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

final categoryListProvider = Provider<AsyncValue<List<ExerciseCategory>>>((ref) {
  final exercisesAsync = ref.watch(exerciseListProvider);
  
  return exercisesAsync.whenData((exercises) {
    final Map<String, int> counts = {};
    for (var ex in exercises) {
      final cat = _mapMuscleToCategory(ex.primaryMuscle);
      counts[cat] = (counts[cat] ?? 0) + 1;
    }
    
    return counts.entries.map((e) => ExerciseCategory(name: e.key, count: e.value)).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  });
});

String _mapMuscleToCategory(String muscle) {
  final chest = ['Chest'];
  final back = ['Back', 'Lower Back', 'Traps'];
  final shoulders = ['Shoulders'];
  final arms = ['Biceps', 'Triceps', 'Forearms'];
  final legs = ['Quadriceps', 'Hamstrings', 'Glutes', 'Calves', 'Adductors', 'Abductors'];
  final core = ['Abs', 'Obliques', 'Core'];
  
  if (chest.contains(muscle)) return 'Chest';
  if (back.contains(muscle)) return 'Back';
  if (shoulders.contains(muscle)) return 'Shoulders';
  if (arms.contains(muscle)) return 'Arms';
  if (legs.contains(muscle)) return 'Legs';
  if (core.contains(muscle)) return 'Abs & Core';
  return muscle; // Fallback to muscle name (Cardio, Full Body, etc.)
}

class ExerciseCategory {
  final String name;
  final int count;
  ExerciseCategory({required this.name, required this.count});
}

final filteredExerciseListProvider = Provider<AsyncValue<List<Exercise>>>((ref) {
  final query = ref.watch(exerciseSearchQueryProvider).toLowerCase();
  final selectedCategory = ref.watch(selectedCategoryProvider);
  final allExercises = ref.watch(exerciseListProvider);

  return allExercises.whenData((list) {
    var filtered = list;
    
    if (selectedCategory != null) {
      filtered = filtered.where((ex) => _mapMuscleToCategory(ex.primaryMuscle) == selectedCategory).toList();
    }
    
    if (query.isNotEmpty) {
      filtered = filtered.where((ex) => 
        ex.name.toLowerCase().contains(query) || 
        ex.primaryMuscle.toLowerCase().contains(query) ||
        ex.equipment.toLowerCase().contains(query)
      ).toList();
    }
    
    return filtered;
  });
});

final exerciseNotifierProvider = StateNotifierProvider<ExerciseNotifier, AsyncValue<void>>((ref) {
  final repo = ref.watch(exerciseRepositoryProvider);
  return ExerciseNotifier(repo, ref);
});

class ExerciseNotifier extends StateNotifier<AsyncValue<void>> {
  final ExerciseRepository _repo;
  final Ref _ref;

  ExerciseNotifier(this._repo, this._ref) : super(const AsyncValue.data(null));

  Future<void> toggleFavorite(int id, bool currentStatus) async {
    await _repo.toggleFavorite(id, !currentStatus);
    _ref.invalidate(exerciseListProvider);
  }
}
