import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';
import '../../services/calculator.dart';
import '../../services/math_engine/math_engine.dart';

class MathLine extends StatelessWidget {
  const MathLine(this.parts, {super.key});
  final List<Object> parts;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 28, fontWeight: FontWeight.bold);
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final p in parts)
            if (p is Ratio)
              IntrinsicWidth(
                child: Column(children: [
                  Text(p.top, style: style),
                  Container(
                      height: 2,
                      color: Theme.of(context).colorScheme.onSurface),
                  Text(p.bottom, style: style),
                ]),
              )
            else
              Text('$p', style: style),
        ],
      ),
    );
  }
}

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key, this.tab = 0});

  final int tab;

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 4,
        initialIndex: tab,
        child: Scaffold(
          appBar: AppBar(
            title: Text(tr('Xisaabiye', 'Calculator')),
            bottom: TabBar(
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              tabs: [
                Tab(text: tr('Caadi', 'Basic')),
                const Tab(text: 'LCM'),
                Tab(text: tr('Jajab', 'Fraction')),
                const Tab(text: 'Algebra'),
              ],
            ),
          ),
          body: const SafeArea(
            child: TabBarView(
                children: [_Basic(), _Lcm(), _Fraction(), _Algebra()]),
          ),
        ),
      );
}

Widget _field(TextEditingController c, String label,
        [TextInputType type = TextInputType.number]) =>
    TextField(
      controller: c,
      keyboardType: type,
      textAlign: TextAlign.center,
      decoration: InputDecoration(
          labelText: label, border: const OutlineInputBorder()),
    );

class _Basic extends StatefulWidget {
  const _Basic();
  @override
  State<_Basic> createState() => _BasicState();
}

class _BasicState extends State<_Basic> {
  String _input = '', _result = '';

  void _press(String k) => setState(() {
        if (k == 'C') {
          _input = _result = '';
        } else if (k == '⌫') {
          if (_input.isNotEmpty) {
            _input = _input.substring(0, _input.length - 1);
          }
        } else if (k == '=') {
          try {
            final v = double.parse(evaluate(_input).toStringAsPrecision(12));
            _result = '$v'.replaceFirst(RegExp(r'\.0$'), '');
          } on FormatException catch (e) {
            _result = e.message;
          }
        } else if (_input.length < 40) {
          _input += k;
        }
      });

  @override
  Widget build(BuildContext context) => Column(children: [
        Expanded(child: Center(child: MathLine([_input, '\n$_result']))),
        for (final row in ['C⌫÷', '789×', '456−', '123+', '0.='])
          Row(children: [
            for (final k in row.split(''))
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: FilledButton.tonal(
                    onPressed: () => _press(k),
                    child: Text(k, style: const TextStyle(fontSize: 24)),
                  ),
                ),
              ),
          ]),
      ]);
}

class _Lcm extends StatefulWidget {
  const _Lcm();
  @override
  State<_Lcm> createState() => _LcmState();
}

class _LcmState extends State<_Lcm> {
  final _c = TextEditingController();
  String _result = '';

  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.all(16), children: [
        _field(_c, tr('Tirooyinka (tusaale 4 6 10)', 'Numbers (e.g. 4 6 10)'), TextInputType.text),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => setState(() {
            final n = RegExp(r'\d+')
                .allMatches(_c.text)
                .map((m) => int.tryParse(m[0]!) ?? 0)
                .toList();
            _result = n.length < 2 ||
                    n.length > 4 ||
                    n.any((v) => v < 1 || v > 10000)
                ? tr('Geli 2–4 tiro (1–10000)', 'Enter 2–4 numbers (1–10000)')
                : 'LCM = ${lcmOf(n)}';
          }),
          child: Text(tr('Xisaabi', 'Calculate')),
        ),
        MathLine([_result]),
      ]);
}

class _Fraction extends StatefulWidget {
  const _Fraction();
  @override
  State<_Fraction> createState() => _FractionState();
}

class _FractionState extends State<_Fraction> {
  final _c = List.generate(4, (_) => TextEditingController());
  String _op = '+';
  List<Object> _result = [];

  Widget _input(int i) => SizedBox(
        width: 100,
        child: Column(children: [
          _field(_c[i], tr('Sare', 'Top')),
          const Divider(thickness: 2),
          _field(_c[i + 1], tr('Hoose', 'Bottom')),
        ]),
      );

  void _run() => setState(() {
        final v = _c.map((c) => BigInt.tryParse(c.text.trim())).toList();
        if (v.contains(null)) {
          _result = [tr('Buuxi dhammaan godadka', 'Fill in every box')];
          return;
        }
        try {
          final a = Frac(v[0]!, v[1]), b = Frac(v[2]!, v[3]);
          final r = switch (_op) {
            '+' => a + b,
            '−' => a - b,
            '×' => a * b,
            _ => a / b,
          };
          _result = [
            '= ',
            r.d == BigInt.one ? '${r.n}' : Ratio('${r.n}', '${r.d}')
          ];
        } on FormatException catch (e) {
          _result = [e.message];
        }
      });

  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.all(16), children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _input(0),
          DropdownButton<String>(
            value: _op,
            items: [
              for (final o in ['+', '−', '×', '÷'])
                DropdownMenuItem(
                    value: o,
                    child: Text(o, style: const TextStyle(fontSize: 28))),
            ],
            onChanged: (o) => setState(() => _op = o!),
          ),
          _input(2),
        ]),
        const SizedBox(height: 12),
        FilledButton(onPressed: _run, child: Text(tr('Xisaabi', 'Calculate'))),
        MathLine(_result),
      ]);
}

class _Algebra extends StatefulWidget {
  const _Algebra();
  @override
  State<_Algebra> createState() => _AlgebraState();
}

class _AlgebraState extends State<_Algebra> {
  final _c = TextEditingController();
  List<List<Object>> _lines = [];

  void _run(List<List<Object>> Function(String) f) => setState(() {
        try {
          _lines = f(_c.text);
        } on FormatException catch (e) {
          _lines = [
            [e.message]
          ];
        }
      });

  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.all(16), children: [
        _field(_c, tr('Tusaale: x^2-5x+6=0 ama 2(x+3)', 'e.g. x^2-5x+6=0 or 2(x+3)'),
            TextInputType.visiblePassword),
        const SizedBox(height: 12),
        Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
          FilledButton.tonal(
              onPressed: () => _run((s) => [polyParts(parsePoly(s))]),
              child: Text(tr('Fududee', 'Simplify / Expand'))),
          FilledButton.tonal(
              onPressed: () => _run(solve), child: Text(tr('Xalli', 'Solve'))),
          FilledButton.tonal(
              onPressed: () => _run((s) => [factorize(s)]),
              child: Text(tr('Isir u kala saar', 'Factorize'))),
        ]),
        for (final line in _lines) MathLine(line),
      ]);
}
