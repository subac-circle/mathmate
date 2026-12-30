import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/exercise_set.dart';
import '../../services/math_engine/math_engine.dart';

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key, required this.set, required this.onNewSet});

  final ExerciseSet set;
  final Future<ExerciseSet> Function() onNewSet;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  late ExerciseSet _set = widget.set;
  bool _showAnswers = false;
  bool _busy = false;

  Future<void> _newSet() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final set = await widget.onNewSet();
      if (!mounted) return;
      setState(() {
        _set = set;
        _showAnswers = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not create: $e')));
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text('${_set.groupName} • ${_set.operation.label}'),
          actions: [
            IconButton(
                onPressed: _newSet,
                tooltip: 'New Set',
                icon: const Icon(Icons.refresh)),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Text(
                  '${_set.createdAt.day}/${_set.createdAt.month}/${_set.createdAt.year}'
                  ' • ${_set.typeLabel}',
                  textAlign: TextAlign.center),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisExtent: 220,
                ),
                itemCount: _set.questions.length,
                itemBuilder: (_, i) => _card(i, _set.questions[i]),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton.icon(
                  onPressed: () =>
                      setState(() => _showAnswers = !_showAnswers),
                  icon: Icon(
                      _showAnswers ? Icons.visibility_off : Icons.visibility),
                  label: Text(_showAnswers ? 'Hide Answers' : 'Show Answers'),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _card(int index, Question q) {
    final top = q.operation == Operation.lcm
        ? 'LCM\n${q.operands.join(', ')}'
        : '${q.operands[0]}\n${q.operation.symbol} ${q.operands[1]}';
    final rest = q.remainder == 0 ? '' : ' R ${q.remainder}';
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Q${index + 1}',
                  style: const TextStyle(
                      color: AppColors.blue, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: IntrinsicWidth(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(top,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                              fontSize: 26, fontWeight: FontWeight.bold)),
                      const Divider(color: AppColors.black, thickness: 2),
                      SizedBox(
                        height: 32,
                        child: Text(
                          _showAnswers ? '${q.answer}$rest' : '',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                              fontSize: 24, color: AppColors.coral),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
