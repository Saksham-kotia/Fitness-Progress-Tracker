import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../../../core/database/database.dart';
import '../../../../core/di/providers.dart';

final bodyMetricsProvider = FutureProvider<List<BodyMeasurement>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.bodyMeasurements)..orderBy([(t) => OrderingTerm.desc(t.date)])).get();
});

final weightMetricsProvider = FutureProvider<List<BodyMeasurement>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.bodyMeasurements)
    ..where((t) => t.type.equals('weight'))
    ..orderBy([(t) => OrderingTerm.asc(t.date)])).get();
});

class MetricsNotifier extends StateNotifier<AsyncValue<void>> {
  MetricsNotifier(this._db, this._ref) : super(const AsyncValue.data(null));

  final AppDatabase _db;
  final Ref _ref;

  Future<void> addMeasurement(String type, double value) async {
    state = const AsyncValue.loading();
    try {
      await _db.into(_db.bodyMeasurements).insert(
        BodyMeasurementsCompanion.insert(
          type: type,
          value: value,
          date: Value(DateTime.now()),
        ),
      );
      state = const AsyncValue.data(null);
      _ref.invalidate(bodyMetricsProvider);
      _ref.invalidate(weightMetricsProvider);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final metricsNotifierProvider = StateNotifierProvider<MetricsNotifier, AsyncValue<void>>((ref) {
  final db = ref.watch(databaseProvider);
  return MetricsNotifier(db, ref);
});
