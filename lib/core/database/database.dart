import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

part 'database.g.dart';

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get phone => text().nullable()();
  IntColumn get age => integer().nullable()();
  RealColumn get targetWeight => real().nullable()();
  TextColumn get weightUnit => text().withDefault(const Constant('kg'))();
  IntColumn get targetCalories => integer().withDefault(const Constant(2000))();
  IntColumn get targetWaterMl => integer().withDefault(const Constant(2500))();
}

class Exercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get primaryMuscle => text()();
  TextColumn get secondaryMuscles => text().nullable()(); 
  TextColumn get category => text()(); // Body part group
  TextColumn get equipment => text()();
  TextColumn get difficulty => text()();
  TextColumn get exerciseType => text()(); // Strength, Cardio, Stretching, etc.
  TextColumn get forceType => text().nullable()(); // Push, Pull, Static
  TextColumn get mechanics => text().nullable()(); // Compound, Isolation
  TextColumn get description => text().nullable()();
  TextColumn get instructions => text().nullable()();
  TextColumn get tips => text().nullable()();
  TextColumn get commonMistakes => text().nullable()();
  TextColumn get safetyPrecautions => text().nullable()();
  TextColumn get variations => text().nullable()();
  TextColumn get imagePath => text().nullable()();
  TextColumn get gifPath => text().nullable()();
  IntColumn get recommendedSets => integer().withDefault(const Constant(3))();
  IntColumn get recommendedReps => integer().withDefault(const Constant(10))();
  IntColumn get restTimeSec => integer().withDefault(const Constant(60))();
  RealColumn get caloriesBurnedFactor => real().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
}

class Routines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class RoutineExercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId => integer().references(Routines, #id, onDelete: KeyAction.cascade)();
  IntColumn get exerciseId => integer().references(Exercises, #id)();
  IntColumn get sortOrder => integer()();
  IntColumn get targetSets => integer().withDefault(const Constant(3))();
}

class WorkoutSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId => integer().nullable().references(Routines, #id)();
  DateTimeColumn get startTime => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get endTime => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
  RealColumn get totalVolume => real().withDefault(const Constant(0))();
}

class ExerciseLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get workoutSessionId => integer().references(WorkoutSessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get exerciseId => integer().references(Exercises, #id)();
  IntColumn get sortOrder => integer()();
  TextColumn get notes => text().nullable()();
}

class WorkoutSets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get exerciseLogId => integer().references(ExerciseLogs, #id, onDelete: KeyAction.cascade)();
  RealColumn get weight => real().withDefault(const Constant(0))();
  IntColumn get reps => integer().withDefault(const Constant(0))();
  TextColumn get type => text().withDefault(const Constant('working'))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  RealColumn get rpe => real().nullable()();
}

class BodyMeasurements extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text()();
  RealColumn get value => real()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
}

class ProgressPhotos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get viewType => text()();
  TextColumn get imagePath => text()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
}

class NutritionLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get foodName => text()();
  IntColumn get calories => integer()();
  RealColumn get protein => real().withDefault(const Constant(0))();
  RealColumn get carbs => real().withDefault(const Constant(0))();
  RealColumn get fats => real().withDefault(const Constant(0))();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
  TextColumn get mealType => text()();
}

class HydrationLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get amountMl => integer()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
}

class SleepLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime()();
  IntColumn get quality => integer().withDefault(const Constant(3))();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
}

class Achievements extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get icon => text()();
  DateTimeColumn get unlockedAt => dateTime().nullable()();
}

@DriftDatabase(tables: [
  Users, Exercises, Routines, RoutineExercises, WorkoutSessions, 
  ExerciseLogs, WorkoutSets, BodyMeasurements, ProgressPhotos,
  NutritionLogs, HydrationLogs, SleepLogs, Achievements
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 7) {
        await m.deleteTable('exercises');
        await m.createTable(exercises);
      }
      if (from < 8) {
        await m.addColumn(users, users.phone);
        await m.addColumn(users, users.age);
      }
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'fitness_tracker.sqlite'));
    return NativeDatabase(file);
  });
}
