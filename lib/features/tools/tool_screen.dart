import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';

/// A formula: its name, the values it needs, and how to work it out.
typedef Formula = (String, List<String>, String Function(List<double>));

String _n(double v) =>
    v.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');

final squareRoot = <Formula>[
  ('√x', ['x'], (v) => '√${_n(v[0])} = ${_n(sqrt(v[0]))}'),
];

final percentage = <Formula>[
  ('a% × b', ['a (%)', 'b'], (v) => _n(v[0] * v[1] / 100)),
  (
    'a / b → %',
    ['a', 'b'],
    (v) => v[1] == 0 ? 'b ≠ 0' : '${_n(v[0] / v[1] * 100)}%'
  ),
];

final geometry = <Formula>[
  (
    tr('Labajibbaar', 'Square'),
    ['a'],
    (v) => 'A = ${_n(v[0] * v[0])},  P = ${_n(4 * v[0])}'
  ),
  (
    tr('Laydi', 'Rectangle'),
    ['a', 'b'],
    (v) => 'A = ${_n(v[0] * v[1])},  P = ${_n(2 * (v[0] + v[1]))}'
  ),
  (
    tr('Saddex-xagal', 'Triangle'),
    [tr('sal', 'base'), tr('joog', 'height')],
    (v) => 'A = ${_n(v[0] * v[1] / 2)}'
  ),
  (
    tr('Goobo', 'Circle'),
    ['r'],
    (v) => 'A ≈ ${_n(pi * v[0] * v[0])},  C ≈ ${_n(2 * pi * v[0])}'
  ),
];

class ToolScreen extends StatefulWidget {
  const ToolScreen(this.title, this.formulas, {super.key});

  final String title;
  final List<Formula> formulas;

  @override
  State<ToolScreen> createState() => _ToolScreenState();
}

class _ToolScreenState extends State<ToolScreen> {
  int _index = 0;
  final _values = <String>['', ''];
  String _result = '';

  void _run() {
    final (_, inputs, solve) = widget.formulas[_index];
    final v = [
      for (var i = 0; i < inputs.length; i++)
        double.tryParse(_values[i].trim()),
    ];
    setState(() => _result = v.any((x) => x == null || x < 0 || !x.isFinite)
        ? tr('Geli tiro sax ah (0 ama ka weyn)', 'Enter numbers, 0 or more')
        : solve(v.cast<double>()));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Wrap(spacing: 8, children: [
            for (var i = 0; i < widget.formulas.length; i++)
              ChoiceChip(
                label: Text(widget.formulas[i].$1),
                selected: _index == i,
                onSelected: (_) => setState(() {
                  _index = i;
                  _values.fillRange(0, 2, '');
                  _result = '';
                }),
              ),
          ]),
          for (var i = 0; i < widget.formulas[_index].$2.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: TextFormField(
                key: ValueKey('$_index-$i'),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                    labelText: widget.formulas[_index].$2[i],
                    border: const OutlineInputBorder()),
                onChanged: (v) => _values[i] = v,
              ),
            ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _run, child: Text(tr('Xisaabi', 'Calculate'))),
          const SizedBox(height: 20),
          Text(_result,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        ]),
      );
}
