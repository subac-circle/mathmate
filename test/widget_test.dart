import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathmate/core/settings/app_prefs.dart';
import 'package:mathmate/data/models/math_group.dart';
import 'package:mathmate/data/models/saved_set.dart';
import 'package:mathmate/data/repositories/group_repository.dart';
import 'package:mathmate/features/exercises/exercise_screen.dart';
import 'package:mathmate/services/math_engine/math_engine.dart';

class FakeRepository extends GroupRepository {
  @override
  Future<List<SavedSet>> history({int? groupId}) async => [];
  @override
  Future<List<Question>?> loadSet(int id) async => null;
  @override
  Future<SavedSet> saveSet(MathGroup group, List<Question> set) async =>
      SavedSet(
          id: 1,
          groupId: 1,
          groupName: 'A',
          createdAt: DateTime(2026),
          questions: set);
}

void main() {
  testWidgets('generate, change, cancel and go back', (tester) async {
    appPrefs.value = const AppPrefs(somali: false);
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
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generate Exercises'));
    await tester.pump();
    expect(find.text('Q2'), findsOneWidget);
    await tester.tap(find.text('Show Answers'));
    await tester.pump();
    expect(find.text('Hide Answers'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('A  1/1'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();
    expect(find.text('A  2/2'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.undo));
    await tester.pump();
    expect(find.text('A  1/2'), findsOneWidget);
  });
}
