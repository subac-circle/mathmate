import '../../services/math_engine/math_engine.dart';

/// One generated set of exercises, as kept in the history.
class SavedSet {
  const SavedSet({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.createdAt,
    required this.questions,
  });

  final int id;
  final int groupId;
  final String groupName;
  final DateTime createdAt;
  final List<Question> questions;

  /// Day, month, year and time to the second.
  String get stamp {
    String two(int v) => '$v'.padLeft(2, '0');
    final t = createdAt;
    return '${two(t.day)}/${two(t.month)}/${t.year}  '
        '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
  }
}
