import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/math_group.dart';
import '../../services/math_engine/math_engine.dart';

/// Phase 1 worksheet with default settings. Sets are not saved yet.
class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key, required this.group});

  final MathGroup group;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  final _engine = MathEngine();
  late Operation _operation = widget.group.operations.first;
  late List<Question> _questions = _generate();
  bool _showAnswers = false;

  List<Question> _generate({Set<String> previous = const {}}) =>
      _engine.generateSet(
        widget.group.questionCount,
        () => switch (_operation) {
          Operation.addition => _engine.addition(digits: 3, carrying: true),
          Operation.subtraction =>
            _engine.subtraction(digits: 2, borrowing: true),
          Operation.multiplication =>
            _engine.multiplication(topDigits: 3, bottomDigits: 1),
          Operation.division => _engine.division(
              dividendDigits: 3, divisorDigits: 1, withRemainder: false),
          Operation.lcm => _engine.lcm(count: 2),
        },
        previous: previous,
      );

  void _newSet() => setState(() {
        _questions = _generate(previous: {for (final q in _questions) q.key});
        _showAnswers = false;
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text('${widget.group.name} • ${_operation.label}'),
          actions: [
            IconButton(
                onPressed: _newSet,
                tooltip: 'New Set',
                icon: const Icon(Icons.refresh)),
          ],
        ),
        body: Column(
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final op in widget.group.operations)
                  ChoiceChip(
                    label: Text(op.label),
                    selected: op == _operation,
                    onSelected: (_) => setState(() {
                      _operation = op;
                      _questions = _generate();
                      _showAnswers = false;
                    }),
                  ),
              ],
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisExtent: 190,
                ),
                itemCount: _questions.length,
                itemBuilder: (_, i) => _card(i, _questions[i]),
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
