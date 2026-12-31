import 'package:flutter/material.dart';

import '../../core/settings/app_prefs.dart';
import '../../data/models/exercise_settings.dart';
import '../../services/math_engine/math_engine.dart';
import '../exercises/worksheet.dart';

class OperationSettings extends StatelessWidget {
  const OperationSettings({
    super.key,
    required this.operation,
    required this.settings,
    required this.onChanged,
  });

  final Operation operation;
  final ExerciseSettings settings;
  final void Function(String key, int value) onChanged;

  Widget _choice(String key, Map<int, String> options) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            for (final o in options.entries)
              ButtonSegment(value: o.key, label: Text(o.value)),
          ],
          selected: {settings[key]},
          onSelectionChanged: (s) => onChanged(key, s.first),
        ),
      );

  Widget _numbers(Map<String, String> fields) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          children: [
            for (final f in fields.entries)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: TextFormField(
                    key: ValueKey(f.key),
                    initialValue: '${settings[f.key]}',
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                        labelText: f.value,
                        border: const OutlineInputBorder()),
                    onChanged: (v) => onChanged(f.key, int.tryParse(v) ?? 0),
                  ),
                ),
              ),
          ],
        ),
      );

  List<Widget> _divisionPart(int part) {
    final x = ExerciseSettings.suffix(part);
    return [
      const Divider(height: 24),
      Text('${tr('Qaybta', 'Part')} $part',
          style: const TextStyle(fontWeight: FontWeight.bold)),
      _numbers({'n_division$x': tr('Imisa su’aal', 'Questions')}),
      _numbers({
        'divN$x': tr('La qaybiye (godle)', 'Dividend digits'),
        'divD$x': tr('Qaybiye (godle)', 'Divisor digits'),
      }),
      _choice('divRem$x', {
        1: tr('Haraa leh', 'Remainder'),
        0: tr('Haraa la’aan', 'No remainder'),
      }),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final error = settings.error(operation);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(opName(operation),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            if (operation != Operation.division)
              _numbers({'n_${operation.name}': tr('Imisa su’aal', 'Questions')}),
            ...switch (operation) {
              Operation.addition => [
                  _choice('addCarry', {
                    1: tr('Qaadasho leh', 'Carrying'),
                    0: tr('Qaadasho la’aan', 'No carrying'),
                  }),
                  _numbers({'addDigits': tr('Imisa godle (1–9)', 'Digits (1–9)')}),
                ],
              Operation.subtraction => [
                  _choice('subBorrow', {
                    1: tr('Daynsi leh', 'Borrowing'),
                    0: tr('Daynsi la’aan', 'No borrowing'),
                  }),
                  _numbers({'subDigits': tr('Imisa godle (1–9)', 'Digits (1–9)')}),
                ],
              Operation.multiplication => [
                  _numbers({
                    'mulTop': tr('Godka kore', 'Top digits'),
                    'mulBottom': tr('Godka hoose', 'Bottom digits'),
                  }),
                  _numbers(
                      {
                    'mulMin': tr('Hoose: laga bilaabo', 'Multiplier from'),
                    'mulMax': tr('Ilaa', 'To'),
                  }),
                ],
              Operation.division => [
                  _choice('divParts', {
                    1: tr('1 qayb', '1 part'),
                    2: tr('2 qayb', '2 parts'),
                    3: tr('3 qayb', '3 parts'),
                  }),
                  for (var part = 1; part <= settings.parts(operation); part++)
                    ..._divisionPart(part),
                ],
              Operation.fraction => [
                  _choice('fracOp',
                      {0: '+', 1: '−', 2: '×', 3: '÷', 4: tr('Qas', 'Mix')}),
                  _numbers({'fracMax': tr('Hooseeyaha ugu weyn', 'Largest denominator')}),
                ],
              Operation.algebra => [
                  _numbers({'algMax': tr('x ugu weyn', 'Largest x')}),
                ],
              Operation.lcm => [
                  _choice('lcmParity', {
                    1: tr('Dhaban', 'Even'),
                    2: tr('Kisi', 'Odd'),
                    0: tr('Isku qas', 'Mixed'),
                  }),
                  _choice('lcmCount', {
                    2: tr('2 tiro', '2 numbers'),
                    3: tr('3 tiro', '3 numbers'),
                    4: tr('4 tiro', '4 numbers'),
                  }),
                  _numbers({
                    'lcmMin': tr('Laga bilaabo', 'From'),
                    'lcmMax': tr('Ilaa', 'To'),
                  }),
                ],
            },
            if (error != null)
              Text(error,
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.secondary)),
          ],
        ),
      ),
    );
  }
}
