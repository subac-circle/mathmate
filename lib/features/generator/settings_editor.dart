import 'package:flutter/material.dart';

import '../../data/models/op_settings.dart';
import '../../services/math_engine/math_engine.dart';

class SettingsEditor extends StatelessWidget {
  const SettingsEditor({
    super.key,
    required this.operation,
    required this.settings,
    required this.onChanged,
  });

  final Operation operation;
  final OpSettings settings;
  final ValueChanged<OpSettings> onChanged;

  Widget _choices(String label, List<int> values, int selected,
          OpSettings Function(int) apply) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(label),
          Wrap(
            spacing: 8,
            children: [
              for (final v in values)
                ChoiceChip(
                  label: Text('$v'),
                  selected: v == selected,
                  onSelected: (_) => onChanged(apply(v)),
                ),
            ],
          ),
        ],
      );

  Widget _toggle(String label) => SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label),
        value: settings.flag,
        onChanged: (v) => onChanged(settings.copyWith(flag: v)),
      );

  @override
  Widget build(BuildContext context) {
    final s = settings;
    final level = [0, 1, 2].where((i) =>
        OpSettings.preset(operation, i).toJson().toString() ==
        s.toJson().toString());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Difficulty Level'),
        Wrap(
          spacing: 8,
          children: [
            for (var i = 0; i < 3; i++)
              ChoiceChip(
                label: Text(const ['Easy', 'Medium', 'Hard'][i]),
                selected: level.contains(i),
                onSelected: (_) => onChanged(OpSettings.preset(operation, i)),
              ),
          ],
        ),
        ...switch (operation) {
          Operation.addition => [
              _choices('Digits', [1, 2, 3, 4, 5], s.digits,
                  (v) => s.copyWith(digits: v)),
              _toggle('With carrying'),
            ],
          Operation.subtraction => [
              _choices('Digits', s.flag ? [2, 3, 4, 5] : [1, 2, 3, 4, 5],
                  s.digits, (v) => s.copyWith(digits: v)),
              _toggle('With borrowing'),
            ],
          Operation.multiplication => [
              _choices('Top number digits', [1, 2, 3], s.digits,
                  (v) => s.copyWith(digits: v)),
              _choices('Multiplier digits', [1, 2, 3], s.digits2,
                  (v) => s.copyWith(digits2: v)),
              const SizedBox(height: 8),
              Text('Multiplier range: ${s.minDigit} to ${s.maxDigit}'),
              RangeSlider(
                min: 1,
                max: 9,
                divisions: 8,
                values: RangeValues(
                    s.minDigit.toDouble(), s.maxDigit.toDouble()),
                onChanged: (r) => onChanged(s.copyWith(
                    minDigit: r.start.round(), maxDigit: r.end.round())),
              ),
            ],
          Operation.division => [
              _choices('Dividend digits', [1, 2, 3, 4, 5], s.digits,
                  (v) => s.copyWith(digits: v)),
              _choices(
                  'Divisor digits',
                  [for (var v = 1; v <= 3 && v <= s.digits; v++) v],
                  s.digits2,
                  (v) => s.copyWith(digits2: v)),
              _toggle('With remainder'),
            ],
          Operation.lcm => [
              _choices('How many numbers', [2, 3, 4], s.lcmCount,
                  (v) => s.copyWith(lcmCount: v)),
              _choices('Largest number', [10, 12, 20, 30, 50, 100], s.lcmMax,
                  (v) => s.copyWith(lcmMax: v)),
            ],
        },
      ],
    );
  }
}
