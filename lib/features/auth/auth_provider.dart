import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/database/database.dart';
import '../../core/di/providers.dart';
import 'package:drift/drift.dart';

final authProvider = StateNotifierProvider<AuthNotifier, User?>((ref) {
  final db = ref.watch(databaseProvider);
  return AuthNotifier(db);
});

class AuthNotifier extends StateNotifier<User?> {
  final AppDatabase _db;

  AuthNotifier(this._db) : super(null) {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final users = await _db.select(_db.users).get();
    if (users.isNotEmpty) {
      state = users.first;
    }
  }

  Future<void> login(String name, String phone, int age) async {
    final id = await _db.into(_db.users).insert(
      UsersCompanion.insert(
        name: name,
        phone: Value(phone),
        age: Value(age),
      ),
    );
    
    state = await (_db.select(_db.users)..where((t) => t.id.equals(id))).getSingle();
  }

  Future<void> logout() async {
    await _db.delete(_db.users).go();
    state = null;
  }
}
