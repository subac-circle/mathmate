import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mathmate/data/models/math_group.dart';
import 'package:mathmate/data/models/op_settings.dart';
import 'package:mathmate/data/repositories/exercise_repository.dart';
import 'package:mathmate/data/repositories/group_repository.dart';
import 'package:mathmate/services/math_engine/math_engine.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  late Directory dir;

  setUp(() async => dir = await Directory.systemTemp.createTemp('mathmate'));
  tearDown(() => dir.delete(recursive: true));

  GroupRepository open() => GroupRepository(
      factory: databaseFactoryFfi, path: '${dir.path}/test.db');

  test('every preset generates questions', () {
    final engine = MathEngine(Random(3));
    for (final op in Operation.values) {
      for (var level = 0; level < 3; level++) {
        for (var i = 0; i < 100; i++) {
          OpSettings.preset(op, level).generate(engine, op);
        }
      }
    }
  });

  test('saved sets and settings survive reopening', () async {
    var groups = open();
    await groups.save(const MathGroup(
      name: 'A',
      className: '4',
      operations: [Operation.division],
      settings: {Operation.division: OpSettings(flag: true)},
    ));
    final group = (await groups.all()).single;
    final first =
        await ExerciseRepository(groups).create(group, Operation.division);
    await groups.close();

    groups = open();
    final exercises = ExerciseRepository(groups);
    final saved = await exercises.latest(group.id!, Operation.division);
    expect(saved!.questions.map((q) => q.answerText),
        first.questions.map((q) => q.answerText));
    expect((await groups.all()).single.settingsFor(Operation.division).flag,
        true);

    final second = await exercises.create(group, Operation.division);
    final old = first.questions.map((q) => q.key).toSet();
    expect(second.questions.where((q) => old.contains(q.key)), isEmpty);
    await groups.close();
  });

  test('upgrading from version 1 keeps groups', () async {
    final db = await databaseFactoryFfi.openDatabase('${dir.path}/test.db',
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) => db.execute(
              'CREATE TABLE groups(id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'name TEXT NOT NULL, class_name TEXT NOT NULL, '
              'operations TEXT NOT NULL, question_count INTEGER NOT NULL)'),
        ));
    await db.insert('groups', {
      'name': 'Old',
      'class_name': '4',
      'operations': 'addition',
      'question_count': 10,
    });
    await db.close();

    final groups = open();
    expect((await groups.all()).single.name, 'Old');
    await groups.close();
  });
}
