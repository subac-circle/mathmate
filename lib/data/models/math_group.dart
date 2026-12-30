import 'dart:convert';

import '../../services/math_engine/math_engine.dart';
import 'op_settings.dart';

class MathGroup {
  const MathGroup({
    this.id,
    required this.name,
    required this.className,
    required this.operations,
    this.questionCount = 10,
    this.settings = const {},
  });

  final int? id;
  final String name;
  final String className;
  final List<Operation> operations;
  final int questionCount;
  final Map<Operation, OpSettings> settings;

  OpSettings settingsFor(Operation op) =>
      settings[op] ?? OpSettings.defaults(op);

  MathGroup copyWith({
    int? questionCount,
    Map<Operation, OpSettings>? settings,
  }) =>
      MathGroup(
        id: id,
        name: name,
        className: className,
        operations: operations,
        questionCount: questionCount ?? this.questionCount,
        settings: settings ?? this.settings,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'class_name': className,
        'operations': operations.map((o) => o.name).join(','),
        'question_count': questionCount,
        'settings': jsonEncode({
          for (final e in settings.entries) e.key.name: e.value.toJson(),
        }),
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
        settings: {
          for (final e in (jsonDecode(map['settings'] as String)
                  as Map<String, dynamic>)
              .entries)
            Operation.values.byName(e.key):
                OpSettings.fromJson(e.value as Map<String, dynamic>),
        },
      );
}
