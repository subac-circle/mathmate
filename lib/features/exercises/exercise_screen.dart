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
    final settings = widget.group.settings;
    final set = <Question>[];
    for (final op in widget.group.operations) {
      for (var part = 1; part <= settings.parts(op); part++) {
        set.addAll(_engine.generateSet(
          part == 1
              ? widget.group.countFor(op)
              : settings['n_${op.name}$part'],
          () => settings.generate(_engine, op, part),
          previous: {...previous.cast<String>(), for (final q in set) q.key},
        ));
      }
    }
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

  void _openLast() {
    final saved = {for (final q in _last!) q.operation};
    setState(() => _questions = _last);
    if (widget.group.operations.any((op) => !saved.contains(op))) {
      _tell('Set-kan waa mid hore. Taabo ↻ si aad u hesho dhammaan hawlaha.');
    }
  }

  /// Heading of the section a question belongs to.
  String _title(Question q) {
    if (q.operation != Operation.division) return q.operation.label;
    final [n, d] = q.operands;
    return 'Division: ${'$n'.length} godle ÷ ${'$d'.length} godle';
  }

  List<Widget> _sections(List<Question> questions) {
    final sections = <String, List<int>>{};
    for (var i = 0; i < questions.length; i++) {
      sections.putIfAbsent(_title(questions[i]), () => []).add(i);
    }
    return [
      for (final section in sections.entries) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(section.key,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.blue)),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 220,
              mainAxisExtent: 190,
            ),
            itemCount: section.value.length,
            itemBuilder: (_, i) {
              final index = section.value[i];
              return _card(index, questions[index]);
            },
          ),
        ),
      ],
    ];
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
                    : _openLast,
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
                  child: CustomScrollView(slivers: _sections(questions)),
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
