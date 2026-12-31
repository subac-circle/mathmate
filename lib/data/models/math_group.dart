import 'dart:convert';

import '../../services/math_engine/math_engine.dart';
import 'exercise_settings.dart';

class MathGroup {
  const MathGroup({
    this.id,
    required this.name,
    required this.className,
    required this.operations,
    this.questionCount = 10,
    this.settings = const ExerciseSettings(),
  });

  final int? id;
  final String name;
  final String className;
  final List<Operation> operations;
  final int questionCount;
  final ExerciseSettings settings;

  int countFor(Operation op) =>
      settings.values['n_${op.name}'] ?? questionCount;

  /// Questions of [op] across all of its parts.
  int totalFor(Operation op) {
    var total = countFor(op);
    for (var part = 2; part <= settings.parts(op); part++) {
      total += settings['n_${op.name}$part'];
    }
    return total;
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'class_name': className,
        'operations': operations.map((o) => o.name).join(','),
        'question_count': questionCount,
        'settings': jsonEncode(settings.values),
      };

  factory MathGroup.fromMap(Map<String, Object?> map) => MathGroup(
        id: map['id'] as int,
        name: map['name'] as String,
        className: map['class_name'] as String,
        operations: (map['operations'] as String)
            .split(',')
            .map(Operation.values.byName)
            .toList(),
        questionCount: map['question_count'] as int,
        settings: ExerciseSettings(Map<String, int>.from(
            jsonDecode(map['settings'] as String) as Map)),
      );
}
