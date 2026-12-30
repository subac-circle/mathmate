import '../../services/math_engine/math_engine.dart';

/// Saved exercise options of one group. Switches are stored as 0 or 1.
class ExerciseSettings {
  const ExerciseSettings([this.values = const {}]);

  static const defaults = {
    'n_addition': 10, 'n_subtraction': 10, 'n_multiplication': 10,
    'n_division': 10, 'n_lcm': 10,
    'addCarry': 1, 'addDigits': 3,
    'subBorrow': 1, 'subDigits': 2,
    'mulTop': 3, 'mulBottom': 1, 'mulMin': 1, 'mulMax': 9,
    'divRem': 0, 'divN': 3, 'divD': 1,
    'lcmParity': 0, 'lcmCount': 2, 'lcmMin': 2, 'lcmMax': 20,
  };

  final Map<String, int> values;

  int operator [](String key) => values[key] ?? defaults[key]!;

  ExerciseSettings set(String key, int value) =>
      ExerciseSettings({...values, key: value});

  /// A message for the teacher if [op] cannot be generated, otherwise null.
  String? error(Operation op) {
    bool digits(String key) => this[key] >= 1 && this[key] <= 9;
    final count = this['n_${op.name}'];
    if (count < 1 || count > 100) return 'Su’aalaha: 1 ilaa 100';
    switch (op) {
      case Operation.addition:
        return digits('addDigits') ? null : 'Godka: 1 ilaa 9';
      case Operation.subtraction:
        if (!digits('subDigits')) return 'Godka: 1 ilaa 9';
        return this['subBorrow'] == 1 && this['subDigits'] < 2
            ? 'Daynsi wuxuu u baahan yahay ugu yaraan 2 godle'
            : null;
      case Operation.multiplication:
        if (!digits('mulTop') || !digits('mulBottom')) return 'Godka: 1 ilaa 9';
        return digits('mulMin') &&
                digits('mulMax') &&
                this['mulMin'] <= this['mulMax']
            ? null
            : 'Tirada hoose: 1 ilaa 9, yaraan ≤ weynaan';
      case Operation.division:
        if (!digits('divN') || !digits('divD')) return 'Godka: 1 ilaa 9';
        return this['divD'] <= this['divN']
            ? null
            : 'Qeybiyuhu kama godad badnaan karo tirada la qeybinayo';
      case Operation.lcm:
        final min = this['lcmMin'], max = this['lcmMax'];
        if (min < 1 || max > 1000 || min > max) return 'Tirooyinka: 1 ilaa 1000';
        final parity = this['lcmParity'];
        var found = 0;
        for (var n = min; n <= max; n++) {
          if (parity == 0 || n % 2 == (parity == 1 ? 0 : 1)) found++;
        }
        return found >= this['lcmCount'] ? null : 'Kala fogee yaraan iyo weynaan';
    }
  }

  Question generate(MathEngine engine, Operation op) => switch (op) {
        Operation.addition => engine.addition(
            digits: this['addDigits'], carrying: this['addCarry'] == 1),
        Operation.subtraction => engine.subtraction(
            digits: this['subDigits'], borrowing: this['subBorrow'] == 1),
        Operation.multiplication => engine.multiplication(
            topDigits: this['mulTop'],
            bottomDigits: this['mulBottom'],
            minDigit: this['mulMin'],
            maxDigit: this['mulMax']),
        Operation.division => engine.division(
            dividendDigits: this['divN'],
            divisorDigits: this['divD'],
            withRemainder: this['divRem'] == 1),
        Operation.lcm => engine.lcm(
            count: this['lcmCount'],
            min: this['lcmMin'],
            max: this['lcmMax'],
            parity: this['lcmParity']),
      };
}
