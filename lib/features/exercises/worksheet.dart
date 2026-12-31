import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../services/calculator.dart';
import '../../services/math_engine/math_engine.dart';
import '../calculator/calculator_screen.dart';

/// Question cards in sections, with the Show Answers button.
class Worksheet extends StatefulWidget {
  const Worksheet({super.key, required this.questions});

  final List<Question> questions;

  @override
  State<Worksheet> createState() => _WorksheetState();
}

class _WorksheetState extends State<Worksheet> {
  bool _showAnswers = false;

  /// Heading of the section a question belongs to.
  String _title(Question q) {
    if (q.operation != Operation.division) return opName(q.operation);
    final [n, d] = q.operands;
    final digits = tr('godle', 'digits');
    return '${opName(q.operation)}: '
        '${'$n'.length} $digits ÷ ${'$d'.length} $digits';
  }

  List<Widget> _sections() {
    final questions = widget.questions;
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
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary)),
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

  Widget _written(Question q) {
    if (q.operation == Operation.algebra) {
      final [a, b, c] = q.operands;
      return Column(children: [
        MathLine(['${a}x + $b = $c']),
        MathLine([_showAnswers ? 'x = ${q.answer}' : '']),
      ]);
    }
    final [a, b, c, d, k] = q.operands;
    return Column(children: [
      MathLine([Ratio('$a', '$b'), ' ${'+−×÷'[k]} ', Ratio('$c', '$d'), ' =']),
      MathLine([
        if (_showAnswers)
          q.remainder == 1
              ? '${q.answer}'
              : Ratio('${q.answer}', '${q.remainder}'),
      ]),
    ]);
  }

  Widget _card(int index, Question q) {
    final colors = Theme.of(context).colorScheme;
    final top = q.operation == Operation.lcm
        ? 'LCM\n${q.operands.join(', ')}'
        : '${q.operands[0]}\n${q.operation.symbol} ${q.operands[1]}';
    final rest = q.remainder == 0 ? '' : ' R ${q.remainder}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Q${index + 1}',
                  style: TextStyle(
                      color: colors.primary, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: q.operation == Operation.fraction ||
                        q.operation == Operation.algebra
                    ? _written(q)
                    : IntrinsicWidth(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(top,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                              fontSize: 26, fontWeight: FontWeight.bold)),
                      Divider(color: colors.onSurface, thickness: 2),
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

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Expanded(child: CustomScrollView(slivers: _sections())),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton.icon(
                onPressed: () => setState(() => _showAnswers = !_showAnswers),
                icon: Icon(
                    _showAnswers ? Icons.visibility_off : Icons.visibility),
                label: Text(_showAnswers
                    ? tr('Qari Jawaabaha', 'Hide Answers')
                    : tr('Muuji Jawaabaha', 'Show Answers')),
              ),
            ),
          ),
        ],
      );
}

String opName(Operation op) => switch (op) {
      Operation.addition => tr('Isu-geyn', 'Addition'),
      Operation.subtraction => tr('Kala-goyn', 'Subtraction'),
      Operation.multiplication => tr('Isku-dhufasho', 'Multiplication'),
      Operation.division => tr('Qaybin', 'Division'),
      Operation.lcm => 'LCM',
      Operation.fraction => tr('Jajab', 'Fraction'),
      Operation.algebra => tr('Aljebra', 'Algebra'),
    };
