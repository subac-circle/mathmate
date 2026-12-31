import 'package:flutter/material.dart';

import '../../data/models/exercise_settings.dart';
import '../../services/math_engine/math_engine.dart';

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
      Text('Qaybta $part',
          style: const TextStyle(fontWeight: FontWeight.bold)),
      _numbers({'n_division$x': 'Imisa su’aal'}),
      _numbers({
        'divN$x': 'La qeybiye (godle)',
        'divD$x': 'Qeybiye (godle)',
      }),
      _choice('divRem$x', {1: 'Haraa leh', 0: 'Haraa la’aan'}),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final error = settings.error(operation);
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(operation.label,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            if (operation != Operation.division)
              _numbers({'n_${operation.name}': 'Imisa su’aal'}),
            ...switch (operation) {
              Operation.addition => [
                  _choice('addCarry', {1: 'Qaadasho leh', 0: 'Qaadasho la’aan'}),
                  _numbers({'addDigits': 'Imisa godle (1–9)'}),
                ],
              Operation.subtraction => [
                  _choice('subBorrow', {1: 'Daynsi leh', 0: 'Daynsi la’aan'}),
                  _numbers({'subDigits': 'Imisa godle (1–9)'}),
                ],
              Operation.multiplication => [
                  _numbers({'mulTop': 'Godka kore', 'mulBottom': 'Godka hoose'}),
                  _numbers(
                      {'mulMin': 'Hoose: laga bilaabo', 'mulMax': 'Ilaa'}),
                ],
              Operation.division => [
                  _choice('divParts', {1: '1 qayb', 2: '2 qayb', 3: '3 qayb'}),
                  for (var part = 1; part <= settings.parts(operation); part++)
                    ..._divisionPart(part),
                ],
              Operation.lcm => [
                  _choice('lcmParity', {1: 'Dhaban', 2: 'Kisi', 0: 'Isku qas'}),
                  _choice('lcmCount', {2: '2 tiro', 3: '3 tiro', 4: '4 tiro'}),
                  _numbers({'lcmMin': 'Laga bilaabo', 'lcmMax': 'Ilaa'}),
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
