import 'dart:math';

enum Operation {
  addition('+', 'Addition'),
  subtraction('−', 'Subtraction'),
  multiplication('×', 'Multiplication'),
  division('÷', 'Division'),
  lcm('LCM', 'LCM');

  const Operation(this.symbol, this.label);
  final String symbol;
  final String label;
}

class Question {
  const Question(this.operation, this.operands, this.answer, [this.remainder = 0]);

  final Operation operation;
  final List<int> operands;
  final int answer;
  final int remainder;

  String get key => '${operation.name}:${operands.join(',')}';

  String get answerText {
    final left = operation == Operation.lcm
        ? 'LCM(${operands.join(', ')})'
        : operands.join(' ${operation.symbol} ');
    final rest = remainder == 0 ? '' : ' R $remainder';
    return '$left = $answer$rest';
  }
}

int gcd(int a, int b) {
  while (b != 0) {
    final t = a % b;
    a = b;
    b = t;
  }
  return a.abs();
}

int lcmOf(List<int> numbers) =>
    numbers.reduce((a, b) => a ~/ gcd(a, b) * b);

bool hasCarry(int a, int b) {
  while (a > 0 && b > 0) {
    if (a % 10 + b % 10 >= 10) return true;
    a ~/= 10;
    b ~/= 10;
  }
  return false;
}

bool hasBorrow(int a, int b) {
  while (b > 0) {
    if (a % 10 < b % 10) return true;
    a ~/= 10;
    b ~/= 10;
  }
  return false;
}

class MathEngine {
  MathEngine([Random? random]) : _random = random ?? Random();

  final Random _random;

  int _between(int min, int max) => min + _random.nextInt(max - min + 1);

  int _low(int digits) => pow(10, digits - 1).toInt();
  int _high(int digits) => pow(10, digits).toInt() - 1;
  int _number(int digits) => _between(_low(digits), _high(digits));

  void _require(bool condition, String message) {
    if (!condition) throw ArgumentError(message);
  }

  Question addition({required int digits, required bool carrying}) {
    _require(digits >= 1 && digits <= 9, 'digits must be 1-9');
    var a = 0;
    var b = 0;
    if (carrying) {
      do {
        a = _number(digits);
        b = _number(digits);
      } while (!hasCarry(a, b));
    } else {
      for (var i = 0; i < digits; i++) {
        final leading = i == 0;
        final x = leading ? _between(1, 8) : _between(0, 9);
        final y = leading ? _between(1, 9 - x) : _between(0, 9 - x);
        a = a * 10 + x;
        b = b * 10 + y;
      }
    }
    return Question(Operation.addition, [a, b], a + b);
  }

  Question subtraction({required int digits, required bool borrowing}) {
    _require(digits >= 1 && digits <= 9, 'digits must be 1-9');
    _require(!borrowing || digits >= 2, 'borrowing needs 2 or more digits');
    var a = 0;
    var b = 0;
    if (borrowing) {
      do {
        a = _number(digits);
        b = _number(digits);
      } while (a < b || !hasBorrow(a, b));
    } else {
      for (var i = 0; i < digits; i++) {
        final leading = i == 0;
        final x = _between(leading ? 1 : 0, 9);
        final y = _between(leading ? 1 : 0, x);
        a = a * 10 + x;
        b = b * 10 + y;
      }
    }
    return Question(Operation.subtraction, [a, b], a - b);
  }

  Question multiplication({
    required int topDigits,
    required int bottomDigits,
    int minDigit = 1,
    int maxDigit = 9,
  }) {
    _require(topDigits >= 1 && topDigits <= 9, 'top digits must be 1-9');
    _require(bottomDigits >= 1 && bottomDigits <= 9, 'bottom digits must be 1-9');
    _require(minDigit >= 1 && maxDigit <= 9 && minDigit <= maxDigit,
        'multiplier range must be inside 1-9');
    final a = _number(topDigits);
    var b = 0;
    for (var i = 0; i < bottomDigits; i++) {
      b = b * 10 + _between(minDigit, maxDigit);
    }
    return Question(Operation.multiplication, [a, b], a * b);
  }

  Question division({
    required int dividendDigits,
    required int divisorDigits,
    required bool withRemainder,
  }) {
    _require(divisorDigits >= 1 && divisorDigits <= dividendDigits,
        'divisor cannot have more digits than dividend');
    _require(dividendDigits <= 9, 'dividend digits must be 1-9');
    final low = _low(dividendDigits);
    final high = _high(dividendDigits);
    while (true) {
      final d = _between(max(2, _low(divisorDigits)), _high(divisorDigits));
      final int n;
      if (withRemainder) {
        n = _between(low, high);
        if (n < d || n % d == 0) continue;
      } else {
        final minQ = max(2, (low + d - 1) ~/ d);
        final maxQ = high ~/ d;
        if (minQ > maxQ) continue;
        n = d * _between(minQ, maxQ);
      }
      return Question(Operation.division, [n, d], n ~/ d, n % d);
    }
  }

  /// [parity]: 0 = any, 1 = even (dhaban), 2 = odd (kisi).
  Question lcm({required int count, int min = 2, int max = 20, int parity = 0}) {
    _require(count >= 2 && count <= 4, 'count must be 2-4');
    _require(min >= 1 && max <= 1000 && max - min + 1 >= count,
        'invalid number range');
    final pool = [
      for (var n = min; n <= max; n++)
        if (parity == 0 || n % 2 == (parity == 1 ? 0 : 1)) n,
    ];
    _require(pool.length >= count, 'not enough numbers in range');
    final numbers = <int>{};
    while (numbers.length < count) {
      numbers.add(pool[_random.nextInt(pool.length)]);
    }
    final list = numbers.toList();
    return Question(Operation.lcm, list, lcmOf(list));
  }

  /// Builds a set, skipping duplicates and [previous] keys where possible.
  List<Question> generateSet(
    int count,
    Question Function() next, {
    Set<String> previous = const {},
  }) {
    _require(count >= 1 && count <= 200, 'count must be 1-200');
    final seen = {...previous};
    final result = <Question>[];
    var misses = 0;
    while (result.length < count) {
      final q = next();
      // Small ranges can run out of new questions, so allow repeats eventually.
      if (seen.add(q.key) || misses++ > count * 20) result.add(q);
    }
    return result;
  }
}
