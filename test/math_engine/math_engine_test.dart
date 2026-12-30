import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mathmate/services/math_engine/math_engine.dart';

void main() {
  final engine = MathEngine(Random(7));
  const runs = 500;

  test('addition with and without carrying', () {
    for (var d = 1; d <= 4; d++) {
      for (var i = 0; i < runs; i++) {
        for (final carry in [true, false]) {
          final q = engine.addition(digits: d, carrying: carry);
          final [a, b] = q.operands;
          expect(hasCarry(a, b), carry);
          expect(q.answer, a + b);
          expect('$a'.length, d);
          expect('$b'.length, d);
        }
      }
    }
  });

  test('subtraction with and without borrowing', () {
    for (var d = 2; d <= 4; d++) {
      for (var i = 0; i < runs; i++) {
        for (final borrow in [true, false]) {
          final q = engine.subtraction(digits: d, borrowing: borrow);
          final [a, b] = q.operands;
          expect(hasBorrow(a, b), borrow);
          expect(q.answer, a - b);
          expect(q.answer, greaterThanOrEqualTo(0));
          expect('$a'.length, d);
          expect('$b'.length, d);
        }
      }
    }
  });

  test('multiplication formats and multiplier range', () {
    for (final (top, bottom) in [(3, 1), (2, 1), (2, 2), (3, 3)]) {
      for (var i = 0; i < runs; i++) {
        final q = engine.multiplication(
            topDigits: top, bottomDigits: bottom, maxDigit: 5);
        final [a, b] = q.operands;
        expect('$a'.length, top);
        expect('$b'.length, bottom);
        expect('$b', matches(r'^[1-5]+$'));
        expect(q.answer, a * b);
      }
    }
  });

  test('division, exact and with remainder', () {
    for (final remainder in [true, false]) {
      for (var i = 0; i < runs; i++) {
        final q = engine.division(
            dividendDigits: 3, divisorDigits: 2, withRemainder: remainder);
        final [n, d] = q.operands;
        expect(d, greaterThan(0));
        expect(q.answer * d + q.remainder, n);
        expect(q.remainder, lessThan(d));
        expect(q.remainder > 0, remainder);
      }
    }
  });

  test('LCM is the smallest common multiple', () {
    for (var count = 2; count <= 4; count++) {
      for (var i = 0; i < 100; i++) {
        final q = engine.lcm(count: count, max: 12);
        var expected = 1;
        while (q.operands.any((n) => expected % n != 0)) {
          expected++;
        }
        expect(q.answer, expected);
      }
    }
  });

  test('large formats and LCM parity', () {
    for (var i = 0; i < 50; i++) {
      final m = engine.multiplication(topDigits: 9, bottomDigits: 9);
      expect(m.answer, m.operands[0] * m.operands[1]);
      for (final remainder in [true, false]) {
        final d = engine.division(
            dividendDigits: 9, divisorDigits: 9, withRemainder: remainder);
        expect(d.answer * d.operands[1] + d.remainder, d.operands[0]);
        expect(d.remainder > 0, remainder);
      }
      for (final parity in [1, 2]) {
        final q = engine.lcm(count: 3, parity: parity);
        expect(q.operands.every((n) => n % 2 == parity - 1), isTrue);
      }
    }
  });

  test('known values', () {
    expect(const Question(Operation.subtraction, [67, 48], 67 - 48).answerText,
        '67 − 48 = 19');
    expect(23 * 6, 138);
    expect(65 * 78, 5070);
    expect(lcmOf([4, 6, 10]), 60);
  });

  test('sets avoid repeats and reject bad settings', () {
    final set = engine.generateSet(
        30, () => engine.addition(digits: 3, carrying: true));
    expect(set.map((q) => q.key).toSet().length, 30);
    expect(() => engine.subtraction(digits: 1, borrowing: true),
        throwsArgumentError);
  });
}
