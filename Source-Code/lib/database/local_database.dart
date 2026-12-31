import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'database_snapshot.dart';
import 'seed_data.dart';

/// Offline-first local persistence manager backed by [SharedPreferences].
class LocalDatabase {
  LocalDatabase(this._prefs);

  static const String storageKey = 'playgroundlens_state_v1';

  final SharedPreferences _prefs;

  static Future<LocalDatabase> open() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalDatabase(prefs);
  }

  /// Loads the persisted snapshot, or seeds fresh demo data if empty or invalid.
  DatabaseSnapshot loadOrSeed() {
    final raw = _prefs.getString(storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final snapshot = DatabaseSnapshot.fromJson(decoded);
        if (!snapshot.isEmpty) {
          return snapshot;
        }
      } catch (_) {
        // Corrupt local payload falls back to fresh seed data.
      }
    }
    return resetToSeed();
  }

  Future<void> save(DatabaseSnapshot snapshot) async {
    await _prefs.setString(storageKey, jsonEncode(snapshot.toJson()));
  }

  DatabaseSnapshot resetToSeed() {
    final snapshot = SeedData.create();
    save(snapshot);
    return snapshot;
  }

  Future<void> clear() async {
    await _prefs.remove(storageKey);
  }
}
