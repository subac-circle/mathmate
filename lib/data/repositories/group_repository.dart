import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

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
        version: 1,
        onCreate: (db, version) => db.execute('''
          CREATE TABLE groups(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            class_name TEXT NOT NULL,
            operations TEXT NOT NULL,
            question_count INTEGER NOT NULL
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

  Future<void> close() async {
    await (await _db)?.close();
    _db = null;
  }
}
