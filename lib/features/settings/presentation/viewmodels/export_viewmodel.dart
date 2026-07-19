import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../../../core/database/database.dart';
import '../../../../core/di/providers.dart';

final exportNotifierProvider = StateNotifierProvider<ExportNotifier, AsyncValue<String?>>((ref) {
  final db = ref.watch(databaseProvider);
  return ExportNotifier(db);
});

class ExportNotifier extends StateNotifier<AsyncValue<String?>> {
  ExportNotifier(this._db) : super(const AsyncValue.data(null));

  final AppDatabase _db;

  Future<void> exportWorkoutsToCSV() async {
    state = const AsyncValue.loading();
    try {
      final sessions = await _db.select(_db.workoutSessions).get();
      
      List<List<dynamic>> rows = [];
      rows.add(['ID', 'Date', 'Start Time', 'End Time', 'Notes', 'Total Volume']);

      for (final s in sessions) {
        rows.add([
          s.id,
          s.startTime.toIso8601String().split('T')[0],
          s.startTime.toIso8601String(),
          s.endTime?.toIso8601String() ?? '',
          s.notes ?? '',
          s.totalVolume,
        ]);
      }

      String csv = ListToCsvConverter().convert(rows);
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/workout_export_${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsString(csv);
      
      state = AsyncValue.data(file.path);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
