import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mathmate/data/models/exercise_settings.dart';
import 'package:mathmate/data/models/math_group.dart';
import 'package:mathmate/services/math_engine/math_engine.dart';

void main() {
  const group = MathGroup(
    name: 'A',
    className: '6',
    operations: [Operation.division],
    settings: ExerciseSettings({
      'n_division': 4,
      'divN': 5,
      'divParts': 2,
      'n_division2': 3,
      'divN2': 6,
      'divD2': 3,
    }),
  );

  test('each division part keeps its own digits and count', () {
    expect(group.totalFor(Operation.division), 7);
    expect(group.settings.error(Operation.division), isNull);
    final engine = MathEngine(Random(1));
    for (final (part, n, d) in [(1, 5, 1), (2, 6, 3)]) {
      final q = group.settings.generate(engine, Operation.division, part);
      expect('${q.operands[0]}'.length, n);
      expect('${q.operands[1]}'.length, d);
    }
  });

  test('a bad second part is reported', () {
    final bad = group.settings.set('divD2', 7);
    expect(bad.error(Operation.division), contains('Qaybta 2'));
  });
}
