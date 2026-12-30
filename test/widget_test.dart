import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathmate/data/models/exercise_set.dart';
import 'package:mathmate/features/exercises/exercise_screen.dart';
import 'package:mathmate/services/math_engine/math_engine.dart';

void main() {
  testWidgets('worksheet hides answers until asked', (tester) async {
    final set = ExerciseSet(
      groupId: 1,
      groupName: 'A',
      operation: Operation.addition,
      typeLabel: 'test',
      createdAt: DateTime(2026, 12, 30),
      questions: const [
        Question(Operation.addition, [256, 789], 1045),
      ],
    );
    await tester.pumpWidget(MaterialApp(
      home: ExerciseScreen(
        set: set,
        onNewSet: () async => set,
      ),
    ));
    expect(find.text('Q1'), findsOneWidget);
    await tester.tap(find.text('Show Answers'));
    await tester.pump();
    expect(find.text('1045'), findsOneWidget);
    expect(find.text('Hide Answers'), findsOneWidget);
  });
}
