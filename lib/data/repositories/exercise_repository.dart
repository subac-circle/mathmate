import '../../services/math_engine/math_engine.dart';
import '../models/exercise_set.dart';
import '../models/math_group.dart';
import 'group_repository.dart';

class ExerciseRepository {
  ExerciseRepository(this._groups, [MathEngine? engine])
      : _engine = engine ?? MathEngine();

  final GroupRepository _groups;
  final MathEngine _engine;

  /// Generates a fresh set from the group's settings and saves it.
  Future<ExerciseSet> create(MathGroup group, Operation op) async {
    final settings = group.settingsFor(op);
    final db = await _groups.database;

    // Avoid questions this group has seen recently.
    final rows = await db.rawQuery('''
      SELECT q.operands FROM questions q
      JOIN exercise_sets s ON s.id = q.set_id
      WHERE s.group_id = ? AND s.operation = ?
      ORDER BY q.id DESC LIMIT 500''', [group.id, op.name]);
    final questions = _engine.generateSet(
      group.questionCount,
      () => settings.generate(_engine, op),
      previous: {for (final r in rows) '${op.name}:${r['operands']}'},
    );

    final createdAt = DateTime.now();
    final label = settings.typeLabel(op);
    final id = await db.transaction((txn) async {
      final setId = await txn.insert('exercise_sets', {
        'group_id': group.id,
        'group_name': group.name,
        'operation': op.name,
        'type_label': label,
        'created_at': createdAt.millisecondsSinceEpoch,
      });
      for (var i = 0; i < questions.length; i++) {
        final q = questions[i];
        await txn.insert('questions', {
          'set_id': setId,
          'position': i,
          'operands': q.operands.join(','),
          'answer': q.answer,
          'remainder': q.remainder,
        });
      }
      return setId;
    });

    return ExerciseSet(
      id: id,
      groupId: group.id!,
      groupName: group.name,
      operation: op,
      typeLabel: label,
      createdAt: createdAt,
      questions: questions,
    );
  }

  /// The most recently saved set for a group and operation, if any.
  Future<ExerciseSet?> latest(int groupId, Operation op) async {
    final db = await _groups.database;
    final sets = await db.query('exercise_sets',
        where: 'group_id = ? AND operation = ?',
        whereArgs: [groupId, op.name],
        orderBy: 'id DESC',
        limit: 1);
    if (sets.isEmpty) return null;
    final set = sets.first;
    final rows = await db.query('questions',
        where: 'set_id = ?', whereArgs: [set['id']], orderBy: 'position');
    return ExerciseSet(
      id: set['id'] as int,
      groupId: groupId,
      groupName: set['group_name'] as String,
      operation: op,
      typeLabel: set['type_label'] as String,
      createdAt:
          DateTime.fromMillisecondsSinceEpoch(set['created_at'] as int),
      questions: [
        for (final r in rows)
          Question(
            op,
            (r['operands'] as String).split(',').map(int.parse).toList(),
            r['answer'] as int,
            r['remainder'] as int,
          ),
      ],
    );
  }
}
