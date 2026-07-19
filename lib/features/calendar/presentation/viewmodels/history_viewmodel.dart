import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../../../core/database/database.dart';
import '../../../../core/di/providers.dart';

final workoutHistoryProvider = FutureProvider<List<WorkoutSession>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.workoutSessions)..orderBy([(t) => OrderingTerm.desc(t.startTime)])).get();
});

final workoutSessionDetailsProvider = FutureProvider.family<List<ExerciseLogWithDetails>, int>((ref, sessionId) async {
  final db = ref.watch(databaseProvider);
  
  final logs = await (db.select(db.exerciseLogs)..where((t) => t.workoutSessionId.equals(sessionId))).get();
  
  final List<ExerciseLogWithDetails> details = [];
  
  for (final log in logs) {
    final exercise = await (db.select(db.exercises)..where((t) => t.id.equals(log.exerciseId))).getSingle();
    final sets = await (db.select(db.workoutSets)..where((t) => t.exerciseLogId.equals(log.id))).get();
    details.add(ExerciseLogWithDetails(log: log, exercise: exercise, sets: sets));
  }
  
  return details;
});

class ExerciseLogWithDetails {
  final ExerciseLog log;
  final Exercise exercise;
  final List<WorkoutSet> sets;
  ExerciseLogWithDetails({required this.log, required this.exercise, required this.sets});
}
