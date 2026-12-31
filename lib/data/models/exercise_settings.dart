import '../../core/settings/app_prefs.dart';
import '../../services/math_engine/math_engine.dart';

/// Saved exercise options of one group. Switches are stored as 0 or 1.
class ExerciseSettings {
  const ExerciseSettings([this.values = const {}]);

  static const defaults = {
    'n_fraction': 10, 'n_algebra': 10, 'fracOp': 4, 'fracMax': 9, 'algMax': 12,
    'n_addition': 10, 'n_subtraction': 10, 'n_multiplication': 10,
    'n_division': 10, 'n_lcm': 10,
    'addCarry': 1, 'addDigits': 3,
    'subBorrow': 1, 'subDigits': 2,
    'mulTop': 3, 'mulBottom': 1, 'mulMin': 1, 'mulMax': 9,
    'divRem': 0, 'divN': 3, 'divD': 1, 'divParts': 1,
    'n_division2': 5, 'divRem2': 0, 'divN2': 5, 'divD2': 2,
    'n_division3': 5, 'divRem3': 0, 'divN3': 5, 'divD3': 3,
    'lcmParity': 0, 'lcmCount': 2, 'lcmMin': 2, 'lcmMax': 20,
  };

  final Map<String, int> values;

  int operator [](String key) => values[key] ?? defaults[key]!;

  ExerciseSettings set(String key, int value) =>
      ExerciseSettings({...values, key: value});

  /// Suffix of the keys belonging to a division part (1, 2 or 3).
  static String suffix(int part) => part == 1 ? '' : '$part';

  /// Only division can be split into several parts.
  int parts(Operation op) => op == Operation.division ? this['divParts'] : 1;

  /// A message for the teacher if [op] cannot be generated, otherwise null.
  String? error(Operation op) {
    bool digits(String key) => this[key] >= 1 && this[key] <= 9;
    final count = this['n_${op.name}'];
    if (count < 1 || count > 100) return tr('Su’aalaha: 1 ilaa 100', 'Questions: 1 to 100');
    switch (op) {
      case Operation.addition:
        return digits('addDigits') ? null : tr('Godka: 1 ilaa 9', 'Digits: 1 to 9');
      case Operation.subtraction:
        if (!digits('subDigits')) return tr('Godka: 1 ilaa 9', 'Digits: 1 to 9');
        return this['subBorrow'] == 1 && this['subDigits'] < 2
            ? tr('Daynsi wuxuu u baahan yahay ugu yaraan 2 godle', 'Borrowing needs at least 2 digits')
            : null;
      case Operation.multiplication:
        if (!digits('mulTop') || !digits('mulBottom')) return tr('Godka: 1 ilaa 9', 'Digits: 1 to 9');
        return digits('mulMin') &&
                digits('mulMax') &&
                this['mulMin'] <= this['mulMax']
            ? null
            : tr('Tirada hoose: 1 ilaa 9, yaraan ≤ weynaan', 'Multiplier: 1 to 9, from ≤ to');
      case Operation.division:
        for (var part = 1; part <= parts(op); part++) {
          final x = suffix(part);
          final n = this['n_division$x'];
          if (n < 1 || n > 100) return tr('Qaybta $part: su’aalaha 1 ilaa 100', 'Part $part: questions 1 to 100');
          if (!digits('divN$x') || !digits('divD$x')) {
            return tr('Qaybta $part: godka 1 ilaa 9', 'Part $part: digits 1 to 9');
          }
          if (this['divD$x'] > this['divN$x']) {
            return tr('Qaybta $part: qaybiyuhu kama godad badnaan karo tiradaas',
                'Part $part: the divisor is longer than the dividend');
          }
        }
        return null;
      case Operation.fraction:
        return this['fracMax'] >= 2 && this['fracMax'] <= 20
            ? null
            : tr('Hooseeye: 2 ilaa 20', 'Denominator: 2 to 20');
      case Operation.algebra:
        return this['algMax'] >= 2 && this['algMax'] <= 100
            ? null
            : tr('Tiro: 2 ilaa 100', 'Range: 2 to 100');
      case Operation.lcm:
        final min = this['lcmMin'], max = this['lcmMax'];
        if (min < 1 || max > 1000 || min > max) return tr('Tirooyinka: 1 ilaa 1000', 'Numbers: 1 to 1000');
        final parity = this['lcmParity'];
        var found = 0;
        for (var n = min; n <= max; n++) {
          if (parity == 0 || n % 2 == (parity == 1 ? 0 : 1)) found++;
        }
        return found >= this['lcmCount'] ? null : tr('Kala fogee yaraan iyo weynaan', 'Widen the range');
    }
  }

  Question generate(MathEngine engine, Operation op, [int part = 1]) =>
      switch (op) {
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
            dividendDigits: this['divN${suffix(part)}'],
            divisorDigits: this['divD${suffix(part)}'],
            withRemainder: this['divRem${suffix(part)}'] == 1),
        Operation.lcm => engine.lcm(
            count: this['lcmCount'],
            min: this['lcmMin'],
            max: this['lcmMax'],
            parity: this['lcmParity']),
        Operation.fraction =>
          engine.fraction(kind: this['fracOp'], max: this['fracMax']),
        Operation.algebra => engine.algebra(max: this['algMax']),
      };
}
