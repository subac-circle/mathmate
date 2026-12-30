import '../../services/math_engine/math_engine.dart';

class MathGroup {
  const MathGroup({
    this.id,
    required this.name,
    required this.className,
    required this.operations,
    this.questionCount = 10,
  });

  final int? id;
  final String name;
  final String className;
  final List<Operation> operations;
  final int questionCount;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'class_name': className,
        'operations': operations.map((o) => o.name).join(','),
        'question_count': questionCount,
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
      );
}
