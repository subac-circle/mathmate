import 'package:flutter_test/flutter_test.dart';
import 'package:mathmate/services/calculator.dart';

void main() {
  test('basic, fractions and algebra', () {
    expect(evaluate('2+3×4−6÷2'), 11);
    expect('${Frac(BigInt.one, BigInt.two) + Frac(BigInt.one, BigInt.from(3))}',
        '5/6');
    expect(polyParts(parsePoly('2(x+3)')).join(), '2x + 6');
    expect(solve('x^2-5x+6=0').map((l) => l.join()), ['x = 3', 'x = 2']);
    expect(factorize('2x^2-8').join(), '2(x − 2)(x + 2)');
  });
}
