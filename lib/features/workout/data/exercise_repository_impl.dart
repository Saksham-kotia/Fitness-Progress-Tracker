import 'package:drift/drift.dart';
import '../../../core/database/database.dart';
import '../../../core/database/exercise_seeds.dart';
import '../domain/exercise_repository.dart';

class ExerciseRepositoryImpl implements ExerciseRepository {
  final AppDatabase _db;

  ExerciseRepositoryImpl(this._db);

  @override
  Future<List<Exercise>> getAllExercises() {
    return _db.select(_db.exercises).get();
  }

  @override
  Future<List<Exercise>> searchExercises(String query) {
    return (_db.select(_db.exercises)
          ..where((tbl) => 
            tbl.name.contains(query) | 
            tbl.primaryMuscle.contains(query) | 
            tbl.equipment.contains(query) |
            tbl.category.contains(query)
          ))
        .get();
  }

  @override
  Future<List<Exercise>> getExercisesByMuscle(String muscle) {
    return (_db.select(_db.exercises)..where((tbl) => tbl.primaryMuscle.equals(muscle))).get();
  }

  @override
  Future<int> addCustomExercise(ExercisesCompanion exercise) {
    return _db.into(_db.exercises).insert(exercise);
  }

  @override
  Future<void> toggleFavorite(int exerciseId, bool isFavorite) {
    return (_db.update(_db.exercises)..where((t) => t.id.equals(exerciseId)))
        .write(ExercisesCompanion(isFavorite: Value(isFavorite)));
  }

  @override
  Future<void> seedInitialData() async {
    final count = await _db.exercises.count().getSingle();
    if (count > 0) return;

    await _db.batch((batch) {
      batch.insertAll(_db.exercises, ExerciseSeeds.initialExercises);
    });
  }
}
