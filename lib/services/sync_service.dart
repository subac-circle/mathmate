import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/exam_store.dart';

enum SyncState { signedOut, synced, offline, conflict }

/// Keeps one cloud copy of the local tables per account. The app always
/// works on SQLite; this runs in the background when there is internet.
class SyncService with WidgetsBindingObserver {
  static const _tables = ['groups', 'history', 'students', 'members', 'results', 'exams'];

  final state = ValueNotifier(SyncState.signedOut);
  Future<void> _queue = Future.value();

  SupabaseClient get _client => Supabase.instance.client;

  bool _ready = false;

  bool get signedIn => _ready && _client.auth.currentUser != null;

  Future<void> start() async {
    await Supabase.initialize(
      url: 'https://buwkfpqmxccmeymbwtur.supabase.co',
      anonKey: 'sb_publishable_bnxIByTUy6GaHADFbLw25g_TYSZMGlB',
    );
    _ready = true;
    WidgetsBinding.instance.addObserver(this);
    Timer.periodic(const Duration(seconds: 30), (_) => sync());
    unawaited(sync());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    unawaited(sync());
  }

  /// Runs one sync at a time. [keepPhone] settles a conflict.
  Future<void> sync({bool? keepPhone}) =>
      _queue = _queue.then((_) => _sync(keepPhone));

  Future<Map<String, Object?>> _snapshot(Database db) async => {
        for (final t in _tables) t: await db.query(t, orderBy: 'id'),
      };

  // A hash that stays the same between app runs.
  int _hash(Object data) => utf8
      .encode(jsonEncode(data))
      .fold(17, (h, b) => (h * 31 + b) & 0x3fffffffffff);

  Future<int?> _read(Database db, String key) async {
    final rows = await db.query('prefs', where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.first['value'] as int?;
  }

  Future<void> _remember(Database db, int rev, int hash) async {
    for (final e in {'sync_rev': rev, 'sync_hash': hash}.entries) {
      await db.insert('prefs', {'key': e.key, 'value': e.value},
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<void> _sync(bool? keepPhone) async {
    try {
      if (_client.auth.currentUser == null) {
        state.value = SyncState.signedOut;
        return;
      }
      final db = await examDb();
      final local = await _snapshot(db);
      final hash = _hash(local);
      final cloud = await _client
          .from('backups')
          .select('rev, data')
          .maybeSingle()
          .timeout(const Duration(seconds: 20));
      final lastRev = await _read(db, 'sync_rev');
      final changed = await _read(db, 'sync_hash') != hash;
      final empty = local.values.every((rows) => (rows as List).isEmpty);
      final rev = cloud?['rev'] as int?;

      var upload = false;
      var download = false;
      if (cloud == null) {
        upload = !empty;
      } else if (rev == lastRev) {
        upload = changed;
      } else if (empty || (lastRev != null && !changed)) {
        download = true;
      } else if (keepPhone == null) {
        state.value = SyncState.conflict;
        return;
      } else {
        upload = keepPhone;
        download = !keepPhone;
      }

      if (upload) {
        final next = (rev ?? 0) + 1;
        await _client.from('backups').upsert({
          'user_id': _client.auth.currentUser!.id,
          'rev': next,
          'data': local,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        }).timeout(const Duration(seconds: 20));
        await _remember(db, next, hash);
      } else if (download) {
        final data = cloud!['data'] as Map<String, dynamic>;
        await db.transaction((txn) async {
          for (final t in _tables) {
            await txn.delete(t);
            for (final row in data[t] as List? ?? []) {
              await txn.insert(t, Map<String, Object?>.from(row as Map));
            }
          }
        });
        await _remember(db, rev!, _hash(await _snapshot(db)));
      }
      state.value = SyncState.synced;
    } catch (e) {
      debugPrint('Sync failed: $e');
      state.value = SyncState.offline;
    }
  }

  /// Signs out only once the cloud has everything, then clears the phone so
  /// the next account does not receive this teacher's data.
  Future<bool> signOut() async {
    await sync();
    if (state.value != SyncState.synced) return false;
    final db = await examDb();
    for (final t in _tables) {
      await db.delete(t);
    }
    await db.delete('prefs', where: "key LIKE 'sync_%'");
    await _client.auth.signOut(scope: SignOutScope.local);
    state.value = SyncState.signedOut;
    return true;
  }
}

final syncService = SyncService();
