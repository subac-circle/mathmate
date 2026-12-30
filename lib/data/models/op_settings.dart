import 'dart:math' as math;

import '../../services/math_engine/math_engine.dart';

/// Exercise settings for one operation.
class OpSettings {
  const OpSettings({
    this.digits = 3,
    this.digits2 = 1,
    this.flag = true,
    this.minDigit = 1,
    this.maxDigit = 9,
    this.lcmCount = 2,
    this.lcmMax = 20,
  });

  /// Digits of the first number (addition and subtraction use it for both).
  final int digits;

  /// Digits of the multiplier or divisor.
  final int digits2;

  /// Carrying, borrowing or remainder, depending on the operation.
  final bool flag;

  final int minDigit;
  final int maxDigit;
  final int lcmCount;
  final int lcmMax;

  static OpSettings defaults(Operation op) => switch (op) {
        Operation.subtraction => const OpSettings(digits: 2),
        Operation.division => const OpSettings(flag: false),
        _ => const OpSettings(),
      };

  /// [level] is 0 (easy), 1 (medium) or 2 (hard).
  static OpSettings preset(Operation op, int level) => switch (op) {
        Operation.addition ||
        Operation.subtraction =>
          OpSettings(digits: level + 2, flag: level > 0),
        Operation.multiplication => OpSettings(
            digits: level == 0 ? 2 : 3,
            digits2: level == 2 ? 2 : 1,
            maxDigit: level == 0 ? 5 : 9),
        Operation.division => OpSettings(
            digits: level + 2,
            digits2: level == 2 ? 2 : 1,
            flag: level == 2),
        Operation.lcm => OpSettings(
            lcmCount: level + 2, lcmMax: const [12, 20, 50][level]),
      };

  OpSettings copyWith({
    int? digits,
    int? digits2,
    bool? flag,
    int? minDigit,
    int? maxDigit,
    int? lcmCount,
    int? lcmMax,
  }) =>
      OpSettings(
        digits: digits ?? this.digits,
        digits2: digits2 ?? this.digits2,
        flag: flag ?? this.flag,
        minDigit: minDigit ?? this.minDigit,
        maxDigit: maxDigit ?? this.maxDigit,
        lcmCount: lcmCount ?? this.lcmCount,
        lcmMax: lcmMax ?? this.lcmMax,
      );

  String typeLabel(Operation op) => switch (op) {
        Operation.addition =>
          '$digits-digit, ${flag ? 'with' : 'without'} carrying',
        Operation.subtraction =>
          '$digits-digit, ${flag ? 'with' : 'without'} borrowing',
        Operation.multiplication =>
          '$digits × $digits2 digit, multiplier $minDigit-$maxDigit',
        Operation.division =>
          '$digits ÷ $digits2 digit, ${flag ? 'with remainder' : 'exact'}',
        Operation.lcm => '$lcmCount numbers, 2-$lcmMax',
      };

  Question generate(MathEngine engine, Operation op) => switch (op) {
        Operation.addition =>
          engine.addition(digits: digits, carrying: flag),
        // Borrowing is impossible with one digit and a positive answer.
        Operation.subtraction => engine.subtraction(
            digits: flag ? math.max(2, digits) : digits, borrowing: flag),
        Operation.multiplication => engine.multiplication(
            topDigits: math.min(digits, 3),
            bottomDigits: digits2,
            minDigit: minDigit,
            maxDigit: maxDigit),
        Operation.division => engine.division(
            dividendDigits: digits,
            divisorDigits: math.min(digits2, digits),
            withRemainder: flag),
        Operation.lcm => engine.lcm(count: lcmCount, max: lcmMax),
      };

  Map<String, Object> toJson() => {
        'digits': digits,
        'digits2': digits2,
        'flag': flag,
        'minDigit': minDigit,
        'maxDigit': maxDigit,
        'lcmCount': lcmCount,
        'lcmMax': lcmMax,
      };

  factory OpSettings.fromJson(Map<String, dynamic> json) => OpSettings(
        digits: json['digits'] as int,
        digits2: json['digits2'] as int,
        flag: json['flag'] as bool,
        minDigit: json['minDigit'] as int,
        maxDigit: json['maxDigit'] as int,
        lcmCount: json['lcmCount'] as int,
        lcmMax: json['lcmMax'] as int,
      );
}
