import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../services/math_engine/math_engine.dart';
import '../../core/settings/app_prefs.dart';
import '../models/math_group.dart';
import '../models/saved_set.dart';

class GroupRepository {
  GroupRepository({DatabaseFactory? factory, String? path})
      : _factory = factory,
        _path = path;

  final DatabaseFactory? _factory;
  final String? _path;
  Future<Database>? _db;

  Future<Database> get db => _database;

  Future<Database> get _database => _db ??= _open();

  Future<Database> _open() async {
    final factory = _factory ?? databaseFactory;
    final path =
        _path ?? p.join(await factory.getDatabasesPath(), 'mathmate.db');
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 5,
        onUpgrade: (db, from, to) async {
          if (from < 2) {
            await db.execute(
                "ALTER TABLE groups ADD COLUMN settings TEXT NOT NULL DEFAULT '{}'");
          }
          if (from < 3) {
            await db.execute('ALTER TABLE groups ADD COLUMN last_set TEXT');
          }
          if (from < 4) await _createHistory(db);
          if (from < 5) await db.execute(_studentsTable);
        },
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE groups(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              class_name TEXT NOT NULL,
              operations TEXT NOT NULL,
              question_count INTEGER NOT NULL,
              settings TEXT NOT NULL DEFAULT '{}',
              last_set TEXT
            )''');
          await _createHistory(db);
          await db.execute(_studentsTable);
        },
      ),
    );
  }

  static const _studentsTable = 'CREATE TABLE students('
      'id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'name TEXT NOT NULL, level INTEGER NOT NULL)';

  /// Weakest students first.
  Future<List<Map<String, Object?>>> students() async =>
      (await _database).query('students', orderBy: 'level, name');

  Future<void> saveStudent(int? id, String name, int level) async {
    final db = await _database;
    final row = {'name': name, 'level': level};
    if (id == null) {
      await db.insert('students', row);
    } else {
      await db.update('students', row, where: 'id = ?', whereArgs: [id]);
    }
  }

  Future<void> deleteStudent(int id) async =>
      (await _database).delete('students', where: 'id = ?', whereArgs: [id]);

  // History keeps the group name and survives when a group is deleted.
  static Future<void> _createHistory(Database db) async {
    await db.execute('''
      CREATE TABLE history(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        group_id INTEGER NOT NULL,
        group_name TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        questions TEXT NOT NULL
      )''');
    await db.execute('CREATE TABLE prefs(key TEXT PRIMARY KEY, value INTEGER)');
  }

  Future<List<MathGroup>> all() async {
    final rows = await (await _database).query('groups', orderBy: 'id');
    return rows.map(MathGroup.fromMap).toList();
  }

  Future<void> save(MathGroup group) async {
    final db = await _database;
    if (group.id == null) {
      await db.insert('groups', group.toMap());
    } else {
      await db.update('groups', group.toMap(),
          where: 'id = ?', whereArgs: [group.id]);
    }
  }

  Future<void> delete(int id) async {
    await (await _database)
        .delete('groups', where: 'id = ?', whereArgs: [id]);
  }

  /// Stores a new set as the group's last one and adds it to the history.
  Future<SavedSet> saveSet(MathGroup group, List<Question> set) async {
    final json = jsonEncode([
      for (final q in set)
        [q.operation.name, q.operands, q.answer, q.remainder],
    ]);
    final now = DateTime.now();
    final id = await (await _database).transaction((txn) async {
      await txn.update('groups', {'last_set': json},
          where: 'id = ?', whereArgs: [group.id]);
      return txn.insert('history', {
        'group_id': group.id,
        'group_name': group.name,
        'created_at': now.millisecondsSinceEpoch,
        'questions': json,
      });
    });
    return SavedSet(
        id: id,
        groupId: group.id!,
        groupName: group.name,
        createdAt: now,
        questions: set);
  }

  Future<List<Question>?> loadSet(int id) async {
    final rows = await (await _database)
        .query('groups', where: 'id = ?', whereArgs: [id]);
    final json = rows.isEmpty ? null : rows.first['last_set'] as String?;
    return json == null ? null : _decode(json);
  }

  /// Newest first, for one group or for all of them.
  Future<List<SavedSet>> history({int? groupId}) async {
    final rows = await (await _database).query('history',
        where: groupId == null ? null : 'group_id = ?',
        whereArgs: groupId == null ? null : [groupId],
        orderBy: 'id DESC',
        limit: 500);
    return [
      for (final r in rows)
        SavedSet(
          id: r['id'] as int,
          groupId: r['group_id'] as int,
          groupName: r['group_name'] as String,
          createdAt:
              DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int),
          questions: _decode(r['questions'] as String),
        ),
    ];
  }

  Future<void> clearHistory() async {
    await (await _database).delete('history');
  }

  static List<Question> _decode(String json) => [
        for (final r in jsonDecode(json) as List)
          Question(Operation.values.byName(r[0] as String),
              List<int>.from(r[1] as List), r[2] as int, r[3] as int),
      ];

  Future<AppPrefs> loadPrefs() async {
    final rows = await (await _database).query('prefs');
    final map = {for (final r in rows) r['key']: r['value']};
    return AppPrefs(somali: map['somali'] != 0, dark: map['dark'] == 1);
  }

  Future<void> savePrefs(AppPrefs prefs) async {
    final db = await _database;
    for (final e in {'somali': prefs.somali, 'dark': prefs.dark}.entries) {
      await db.insert('prefs', {'key': e.key, 'value': e.value ? 1 : 0},
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  Future<void> close() async {
    await (await _db)?.close();
    _db = null;
  }
}

/// The one database connection shared by the whole app.
final repository = GroupRepository();
