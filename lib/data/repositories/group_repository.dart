import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../services/math_engine/math_engine.dart';
import '../models/math_group.dart';

class GroupRepository {
  GroupRepository({DatabaseFactory? factory, String? path})
      : _factory = factory,
        _path = path;

  final DatabaseFactory? _factory;
  final String? _path;
  Future<Database>? _db;

  Future<Database> get _database => _db ??= _open();

  Future<Database> _open() async {
    final factory = _factory ?? databaseFactory;
    final path =
        _path ?? p.join(await factory.getDatabasesPath(), 'mathmate.db');
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 3,
        onUpgrade: (db, from, to) async {
          if (from < 2) {
            await db.execute(
                "ALTER TABLE groups ADD COLUMN settings TEXT NOT NULL DEFAULT '{}'");
          }
          if (from < 3) {
            await db.execute('ALTER TABLE groups ADD COLUMN last_set TEXT');
          }
        },
        onCreate: (db, version) => db.execute('''
          CREATE TABLE groups(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            class_name TEXT NOT NULL,
            operations TEXT NOT NULL,
            question_count INTEGER NOT NULL,
            settings TEXT NOT NULL DEFAULT '{}',
            last_set TEXT
          )'''),
      ),
    );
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

  Future<void> saveSet(int id, List<Question> set) async {
    final json = jsonEncode([
      for (final q in set)
        [q.operation.name, q.operands, q.answer, q.remainder],
    ]);
    await (await _database).update('groups', {'last_set': json},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Question>?> loadSet(int id) async {
    final rows = await (await _database)
        .query('groups', where: 'id = ?', whereArgs: [id]);
    final json = rows.isEmpty ? null : rows.first['last_set'] as String?;
    if (json == null) return null;
    return [
      for (final r in jsonDecode(json) as List)
        Question(Operation.values.byName(r[0] as String),
            List<int>.from(r[1] as List), r[2] as int, r[3] as int),
    ];
  }

  Future<void> close() async {
    await (await _db)?.close();
    _db = null;
  }
}
