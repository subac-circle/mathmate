import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/math_group.dart';
import '../../data/repositories/group_repository.dart';
import '../../services/math_engine/math_engine.dart';

/// Offers a new set or the last saved one, then shows the worksheet.
class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen(
      {super.key, required this.group, required this.repository});

  final MathGroup group;
  final GroupRepository repository;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  final _engine = MathEngine();
  List<Question>? _questions, _last;
  bool _showAnswers = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final last = await widget.repository.loadSet(widget.group.id!);
      if (mounted) setState(() => _last = last);
    } catch (e) {
      _tell('Could not load: $e');
    }
  }

  void _tell(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _newSet() async {
    final previous = {for (final q in _questions ?? _last ?? []) q.key};
    final set = [
      for (final op in widget.group.operations)
        ..._engine.generateSet(
          widget.group.countFor(op),
          () => widget.group.settings.generate(_engine, op),
          previous: previous.cast<String>(),
        ),
    ];
    setState(() {
      _questions = set;
      _showAnswers = false;
    });
    try {
      await widget.repository.saveSet(widget.group.id!, set);
    } catch (e) {
      _tell('Could not save: $e');
    }
  }

  Widget _start() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: AppColors.coral,
                    minimumSize: const Size.fromHeight(90)),
                onPressed: _newSet,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Generate Exercises'),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(90)),
                onPressed: _last == null
                    ? null
                    : () => setState(() => _questions = _last),
                icon: const Icon(Icons.history),
                label: const Text('Open Last Set'),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final questions = _questions;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.group.name),
        actions: [
          if (questions != null)
            IconButton(
                onPressed: _newSet,
                tooltip: 'New Set',
                icon: const Icon(Icons.refresh)),
        ],
      ),
      body: questions == null
          ? _start()
          : Column(
              children: [
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      mainAxisExtent: 190,
                    ),
                    itemCount: questions.length,
                    itemBuilder: (_, i) => _card(i, questions[i]),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: FilledButton.icon(
                      onPressed: () =>
                          setState(() => _showAnswers = !_showAnswers),
                      icon: Icon(_showAnswers
                          ? Icons.visibility_off
                          : Icons.visibility),
                      label: Text(
                          _showAnswers ? 'Hide Answers' : 'Show Answers'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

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
