import '../../services/math_engine/math_engine.dart';

class ExerciseSet {
  const ExerciseSet({
    this.id,
    required this.groupId,
    required this.groupName,
    required this.operation,
    required this.typeLabel,
    required this.createdAt,
    required this.questions,
  });

  final int? id;
  final int groupId;
  final String groupName;
  final Operation operation;
  final String typeLabel;
  final DateTime createdAt;
  final List<Question> questions;
}
