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

  Future<Database> get database => _db ??= _open();

  Future<Database> _open() async {
    final factory = _factory ?? databaseFactory;
    final path =
        _path ?? p.join(await factory.getDatabasesPath(), 'mathmate.db');
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE groups(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              class_name TEXT NOT NULL,
              operations TEXT NOT NULL,
              question_count INTEGER NOT NULL,
              settings TEXT NOT NULL DEFAULT '{}'
            )''');
          await _createExerciseTables(db);
        },
        onUpgrade: (db, from, to) async {
          if (from < 2) {
            await db.execute(
                "ALTER TABLE groups ADD COLUMN settings TEXT NOT NULL DEFAULT '{}'");
            await _createExerciseTables(db);
          }
        },
      ),
    );
  }

  // Sets keep the group name and have no link to groups, so history survives
  // when a group is deleted.
  static Future<void> _createExerciseTables(Database db) async {
    await db.execute('''
      CREATE TABLE exercise_sets(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        group_id INTEGER NOT NULL,
        group_name TEXT NOT NULL,
        operation TEXT NOT NULL,
        type_label TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE questions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        set_id INTEGER NOT NULL
          REFERENCES exercise_sets(id) ON DELETE CASCADE,
        position INTEGER NOT NULL,
        operands TEXT NOT NULL,
        answer INTEGER NOT NULL,
        remainder INTEGER NOT NULL
      )''');
  }

  Future<List<MathGroup>> all() async {
    final rows = await (await database).query('groups', orderBy: 'id');
    return rows.map(MathGroup.fromMap).toList();
  }

  Future<void> save(MathGroup group) async {
    final db = await database;
    if (group.id == null) {
      await db.insert('groups', group.toMap());
    } else {
      await db.update('groups', group.toMap(),
          where: 'id = ?', whereArgs: [group.id]);
    }
  }

  Future<void> delete(int id) async {
    await (await database)
        .delete('groups', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    await (await _db)?.close();
    _db = null;
  }
}
