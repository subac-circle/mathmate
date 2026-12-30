import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathmate/data/models/math_group.dart';
import 'package:mathmate/features/exercises/exercise_screen.dart';
import 'package:mathmate/services/math_engine/math_engine.dart';

void main() {
  testWidgets('worksheet hides answers until asked', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: ExerciseScreen(
        group: MathGroup(
            name: 'A',
            className: '4',
            operations: [Operation.addition],
            questionCount: 2),
      ),
    ));
    expect(find.text('Q1'), findsOneWidget);
    await tester.tap(find.text('Show Answers'));
    await tester.pump();
    expect(find.text('Hide Answers'), findsOneWidget);
  });
}
