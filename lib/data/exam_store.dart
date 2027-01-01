import 'package:sqflite/sqflite.dart';

import 'repositories/group_repository.dart';

/// Database with the group member and exam result tables.
Future<Database> examDb() async {
  final db = await repository.db;
  await db.execute('CREATE TABLE IF NOT EXISTS members('
      'id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'group_id INTEGER NOT NULL, student_id INTEGER NOT NULL)');
  await db.execute('CREATE TABLE IF NOT EXISTS results('
      'id INTEGER PRIMARY KEY AUTOINCREMENT, group_id INTEGER NOT NULL, '
      'student_id INTEGER NOT NULL, exam INTEGER NOT NULL, '
      'score INTEGER NOT NULL, total INTEGER NOT NULL)');
  await db.execute('CREATE TABLE IF NOT EXISTS exams('
      'id INTEGER PRIMARY KEY, name TEXT NOT NULL, group_id INTEGER NOT NULL)');
  return db;
}

Future<List<Map<String, Object?>>> membersOf(int groupId) async =>
    (await examDb()).rawQuery(
        'SELECT s.id, s.name FROM students s WHERE s.id IN '
        '(SELECT student_id FROM members WHERE group_id = ?) '
        'ORDER BY s.name COLLATE NOCASE',
        [groupId]);

/// Adds a name to the group, reusing the student if the name already exists.
Future<Map<String, Object?>> addMember(int groupId, String name) async {
  final db = await examDb();
  final found = await db.query('students',
      where: 'name = ? COLLATE NOCASE', whereArgs: [name]);
  final id = found.isEmpty
      ? await db.insert('students', {'name': name, 'level': 2})
      : found.first['id'] as int;
  final row = {'group_id': groupId, 'student_id': id};
  final member = await db.query('members',
      where: 'group_id = ? AND student_id = ?', whereArgs: [groupId, id]);
  if (member.isEmpty) await db.insert('members', row);
  return {'id': id, 'name': name};
}
