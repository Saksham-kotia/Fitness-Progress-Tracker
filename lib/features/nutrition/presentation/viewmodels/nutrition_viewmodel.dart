import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../../../core/database/database.dart';
import '../../../../core/di/providers.dart';

final nutritionLogsProvider = FutureProvider<List<NutritionLog>>((ref) {
  final db = ref.watch(databaseProvider);
  final today = DateTime.now();
  final startOfDay = DateTime(today.year, today.month, today.day);
  return (db.select(db.nutritionLogs)
    ..where((t) => t.date.isBiggerOrEqualValue(startOfDay))
    ..orderBy([(t) => OrderingTerm.desc(t.date)])).get();
});

final dailyNutritionSummaryProvider = Provider<AsyncValue<NutritionSummary>>((ref) {
  final logsAsync = ref.watch(nutritionLogsProvider);
  return logsAsync.whenData((logs) {
    int calories = 0;
    double protein = 0;
    double carbs = 0;
    double fats = 0;
    for (final log in logs) {
      calories += log.calories;
      protein += log.protein;
      carbs += log.carbs;
      fats += log.fats;
    }
    return NutritionSummary(calories: calories, protein: protein, carbs: carbs, fats: fats);
  });
});

class NutritionSummary {
  final int calories;
  final double protein;
  final double carbs;
  final double fats;
  NutritionSummary({required this.calories, required this.protein, required this.carbs, required this.fats});
}

class NutritionNotifier extends StateNotifier<AsyncValue<void>> {
  NutritionNotifier(this._db, this._ref) : super(const AsyncValue.data(null));

  final AppDatabase _db;
  final Ref _ref;

  Future<void> addLog(String name, int calories, double protein, double carbs, double fats, String mealType) async {
    state = const AsyncValue.loading();
    try {
      await _db.into(_db.nutritionLogs).insert(
        NutritionLogsCompanion.insert(
          foodName: name,
          calories: calories,
          protein: Value(protein),
          carbs: Value(carbs),
          fats: Value(fats),
          mealType: mealType,
          date: Value(DateTime.now()),
        ),
      );
      state = const AsyncValue.data(null);
      _ref.invalidate(nutritionLogsProvider);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final nutritionNotifierProvider = StateNotifierProvider<NutritionNotifier, AsyncValue<void>>((ref) {
  final db = ref.watch(databaseProvider);
  return NutritionNotifier(db, ref);
});
