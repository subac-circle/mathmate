import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathmate/data/models/math_group.dart';
import 'package:mathmate/data/repositories/group_repository.dart';
import 'package:mathmate/features/exercises/exercise_screen.dart';
import 'package:mathmate/services/math_engine/math_engine.dart';

class FakeRepository extends GroupRepository {
  @override
  Future<List<Question>?> loadSet(int id) async => null;
  @override
  Future<void> saveSet(int id, List<Question> set) async {}
}

void main() {
  testWidgets('generate, then show answers', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: ExerciseScreen(
        repository: FakeRepository(),
        group: const MathGroup(
            id: 1,
            name: 'A',
            className: '4',
            operations: [Operation.addition],
            questionCount: 2),
      ),
    ));
    await tester.tap(find.text('Generate Exercises'));
    await tester.pump();
    expect(find.text('Q2'), findsOneWidget);
    await tester.tap(find.text('Show Answers'));
    await tester.pump();
    expect(find.text('Hide Answers'), findsOneWidget);
  });
}
