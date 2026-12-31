import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mathmate/core/settings/app_prefs.dart';
import 'package:mathmate/data/models/exercise_settings.dart';
import 'package:mathmate/data/models/math_group.dart';
import 'package:mathmate/data/repositories/group_repository.dart';
import 'package:mathmate/services/math_engine/math_engine.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  test('groups persist after reopening, update and delete', () async {
    final dir = await Directory.systemTemp.createTemp('mathmate');
    addTearDown(() => dir.delete(recursive: true));
    GroupRepository open() => GroupRepository(
        factory: databaseFactoryFfi, path: '${dir.path}/test.db');

    var repo = open();
    await repo.save(const MathGroup(
        name: 'Group A',
        className: 'Fasalka 4aad',
        operations: [Operation.addition, Operation.lcm],
        settings: ExerciseSettings({'addCarry': 0, 'addDigits': 5})));
    await repo.close();

    repo = open();
    final saved = (await repo.all()).single;
    expect(saved.operations, [Operation.addition, Operation.lcm]);
    expect(saved.settings['addDigits'], 5);
    expect(saved.settings['addCarry'], 0);

    await repo.save(MathGroup(
        id: saved.id,
        name: 'Group B',
        className: saved.className,
        operations: saved.operations));
    expect((await repo.all()).single.name, 'Group B');

    const question = Question(Operation.addition, [2, 3], 5);
    await repo.saveSet(saved, [question]);
    await repo.saveSet(saved, [question]);
    await repo.savePrefs(const AppPrefs(somali: false, dark: true));
    await repo.close();
    repo = open();
    final history = await repo.history(groupId: saved.id);
    expect(history.length, 2);
    expect(history.first.id, greaterThan(history.last.id));
    expect(history.first.questions.single.answer, 5);
    expect((await repo.loadPrefs()).dark, isTrue);

    await repo.delete(saved.id!);
    expect((await repo.history()).length, 2);
    expect(await repo.all(), isEmpty);
    await repo.close();
  });
}
