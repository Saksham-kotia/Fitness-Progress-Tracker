import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../../../core/database/database.dart';
import '../../../../core/di/providers.dart';

class ActiveWorkoutState {
  final WorkoutSession? session;
  final List<ExerciseWithLogs> exercises;
  final DateTime? startTime;

  ActiveWorkoutState({
    this.session,
    this.exercises = const [],
    this.startTime,
  });

  ActiveWorkoutState copyWith({
    WorkoutSession? session,
    List<ExerciseWithLogs>? exercises,
    DateTime? startTime,
  }) {
    return ActiveWorkoutState(
      session: session ?? this.session,
      exercises: exercises ?? this.exercises,
      startTime: startTime ?? this.startTime,
    );
  }
}

class ExerciseWithLogs {
  final Exercise exercise;
  final List<WorkoutSet> sets;
  final String? notes;

  ExerciseWithLogs({
    required this.exercise,
    this.sets = const [],
    this.notes,
  });
}

class WorkoutSessionNotifier extends StateNotifier<ActiveWorkoutState> {
  WorkoutSessionNotifier(this._db) : super(ActiveWorkoutState());

  final AppDatabase _db;

  void startEmptyWorkout() {
    state = ActiveWorkoutState(
      startTime: DateTime.now(),
      exercises: [],
    );
  }

  void addExercise(Exercise exercise) {
    final newExercise = ExerciseWithLogs(
      exercise: exercise,
      sets: [
        WorkoutSet(id: 0, exerciseLogId: 0, weight: 0, reps: 0, type: 'working', isCompleted: false),
      ],
    );
    state = state.copyWith(
      exercises: [...state.exercises, newExercise],
    );
  }

  void updateSet(int exerciseIndex, int setIndex, WorkoutSet updatedSet) {
    final updatedExercises = List<ExerciseWithLogs>.from(state.exercises);
    final exercise = updatedExercises[exerciseIndex];
    final updatedSets = List<WorkoutSet>.from(exercise.sets);
    updatedSets[setIndex] = updatedSet;
    
    updatedExercises[exerciseIndex] = ExerciseWithLogs(
      exercise: exercise.exercise,
      sets: updatedSets,
      notes: exercise.notes,
    );
    
    state = state.copyWith(exercises: updatedExercises);
  }

  void addSet(int exerciseIndex) {
    final updatedExercises = List<ExerciseWithLogs>.from(state.exercises);
    final exercise = updatedExercises[exerciseIndex];
    
    final lastSet = exercise.sets.isNotEmpty ? exercise.sets.last : null;
    final newSet = WorkoutSet(
      id: 0, 
      exerciseLogId: 0, 
      weight: lastSet?.weight ?? 0, 
      reps: lastSet?.reps ?? 0, 
      type: 'working', 
      isCompleted: false
    );
    
    updatedExercises[exerciseIndex] = ExerciseWithLogs(
      exercise: exercise.exercise,
      sets: [...exercise.sets, newSet],
      notes: exercise.notes,
    );
    
    state = state.copyWith(exercises: updatedExercises);
  }

  Future<void> finishWorkout() async {
    if (state.startTime == null) return;

    await _db.transaction(() async {
      final sessionId = await _db.into(_db.workoutSessions).insert(
        WorkoutSessionsCompanion(
          startTime: Value(state.startTime!),
          endTime: Value(DateTime.now()),
        ),
      );

      for (var i = 0; i < state.exercises.length; i++) {
        final exWithLog = state.exercises[i];
        final logId = await _db.into(_db.exerciseLogs).insert(
          ExerciseLogsCompanion(
            workoutSessionId: Value(sessionId),
            exerciseId: Value(exWithLog.exercise.id),
            sortOrder: Value(i),
            notes: Value(exWithLog.notes),
          ),
        );

        for (final set in exWithLog.sets) {
          await _db.into(_db.workoutSets).insert(
            WorkoutSetsCompanion(
              exerciseLogId: Value(logId),
              weight: Value(set.weight),
              reps: Value(set.reps),
              type: Value(set.type),
              isCompleted: Value(set.isCompleted),
            ),
          );
        }
      }
    });

    state = ActiveWorkoutState();
  }
}

final workoutSessionProvider = StateNotifierProvider<WorkoutSessionNotifier, ActiveWorkoutState>((ref) {
  final db = ref.watch(databaseProvider);
  return WorkoutSessionNotifier(db);
});
