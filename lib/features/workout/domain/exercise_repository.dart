import '../../../core/database/database.dart';

abstract class ExerciseRepository {
  Future<List<Exercise>> getAllExercises();
  Future<List<Exercise>> searchExercises(String query);
  Future<List<Exercise>> getExercisesByMuscle(String muscle);
  Future<int> addCustomExercise(ExercisesCompanion exercise);
  Future<void> toggleFavorite(int exerciseId, bool isFavorite);
  Future<void> seedInitialData();
}
