import '../core/settings/app_prefs.dart';

BigInt _big(int v) => BigInt.from(v);

class Frac {
  factory Frac(BigInt n, [BigInt? d]) {
    final b = d ?? BigInt.one;
    if (b == BigInt.zero) throw FormatException(tr('Eber looma qaybin karo', 'Cannot divide by zero'));
    final g = n.gcd(b) * (b.isNegative ? -BigInt.one : BigInt.one);
    return Frac._(n ~/ g, b ~/ g);
  }
  Frac._(this.n, this.d);
  factory Frac.of(int n) => Frac(_big(n));

  final BigInt n, d;
  bool get isZero => n == BigInt.zero;
  Frac operator +(Frac o) => Frac(n * o.d + o.n * d, d * o.d);
  Frac operator -(Frac o) => Frac(n * o.d - o.n * d, d * o.d);
  Frac operator *(Frac o) => Frac(n * o.n, d * o.d);
  Frac operator /(Frac o) => Frac(n * o.d, d * o.n);
  Frac operator -() => Frac(-n, d);
  @override
  String toString() => d == BigInt.one ? '$n' : '$n/$d';
}

/// A stacked fraction for display.
class Ratio {
  const Ratio(this.top, this.bottom);
  final String top, bottom;
}

/// + − × ÷ with the usual order of operations.
double evaluate(String input) {
  final tokens = RegExp(r'\d*\.?\d+\.?|[+−×÷]')
      .allMatches(input)
      .map((m) => m[0]!)
      .toList();
  if (tokens.join() != input) throw FormatException(tr('Khalad', 'Invalid input'));
  var i = 0;
  double number() {
    if (i >= tokens.length) throw FormatException(tr('Khalad', 'Invalid input'));
    if (tokens[i] == '−') {
      i++;
      return -number();
    }
    final n = double.tryParse(tokens[i++]);
    if (n == null) throw FormatException(tr('Khalad', 'Invalid input'));
    return n;
  }

  double term() {
    var v = number();
    while (i < tokens.length && (tokens[i] == '×' || tokens[i] == '÷')) {
      final op = tokens[i++];
      final r = number();
      if (op == '÷' && r == 0) {
        throw FormatException(tr('Eber looma qaybin karo', 'Cannot divide by zero'));
      }
      v = op == '×' ? v * r : v / r;
    }
    return v;
  }

  if (tokens.isEmpty) throw FormatException(tr('Khalad', 'Invalid input'));
  var v = term();
  while (i < tokens.length) {
    final op = tokens[i++];
    if (op != '+' && op != '−') throw FormatException(tr('Khalad', 'Invalid input'));
    final r = term();
    v = op == '+' ? v + r : v - r;
  }
  return v;
}

// Polynomials in x: index = power.
typedef Poly = List<Frac>;

Poly _trim(Poly p) {
  while (p.length > 1 && p.last.isZero) {
    p.removeLast();
  }
  return p;
}

Poly _add(Poly a, Poly b) => _trim([
      for (var i = 0; i < a.length || i < b.length; i++)
        (i < a.length ? a[i] : Frac.of(0)) + (i < b.length ? b[i] : Frac.of(0)),
    ]);

Poly _mul(Poly a, Poly b) {
  final r = List.generate(a.length + b.length - 1, (_) => Frac.of(0));
  for (var i = 0; i < a.length; i++) {
    for (var j = 0; j < b.length; j++) {
      r[i + j] = r[i + j] + a[i] * b[j];
    }
  }
  if (r.length > 13) throw FormatException(tr('Aad ayuu u weyn yahay', 'Too large'));
  return _trim(r);
}

Poly parsePoly(String input) {
  final s = input.replaceAll(' ', '').replaceAll('−', '-').toLowerCase();
  if (s.isEmpty || s.length > 60) throw FormatException(tr('Khalad', 'Invalid input'));
  var i = 0;
  String peek() => i < s.length ? s[i] : '';
  String digits() {
    final start = i;
    while (RegExp(r'\d').hasMatch(peek())) {
      i++;
    }
    if (start == i) throw FormatException(tr('Khalad', 'Invalid input'));
    return s.substring(start, i);
  }

  late Poly Function() expr;
  Poly factor() {
    if (peek() == '-') {
      i++;
      return _mul([Frac.of(-1)], factor());
    }
    Poly v;
    if (peek() == '(') {
      i++;
      v = expr();
      if (peek() != ')') throw FormatException(tr('Qaanso ayaa maqan', 'Missing bracket'));
      i++;
    } else if (peek() == 'x') {
      i++;
      v = [Frac.of(0), Frac.of(1)];
    } else {
      v = [Frac(BigInt.parse(digits()))];
    }
    if (peek() == '^') {
      i++;
      final e = int.parse(digits());
      if (e > 6) throw FormatException(tr('Jibbaarka ugu badan waa 6', 'Highest power is 6'));
      final base = v;
      v = [Frac.of(1)];
      for (var k = 0; k < e; k++) {
        v = _mul(v, base);
      }
    }
    return v;
  }

  Poly term() {
    var v = factor();
    while (true) {
      if (peek() == '*') {
        i++;
        v = _mul(v, factor());
      } else if (peek() == '/') {
        i++;
        final d = factor();
        if (d.length > 1) {
          throw FormatException(tr('x looma qaybin karo halkan', 'Cannot divide by x here'));
        }
        v = _mul(v, [Frac.of(1) / d[0]]);
      } else if (peek() == 'x' || peek() == '(') {
        v = _mul(v, factor());
      } else {
        return v;
      }
    }
  }

  expr = () {
    var v = term();
    while (peek() == '+' || peek() == '-') {
      final minus = s[i++] == '-';
      final t = term();
      v = _add(v, minus ? _mul([Frac.of(-1)], t) : t);
    }
    return v;
  };
  final result = expr();
  if (i != s.length) throw FormatException(tr('Khalad', 'Invalid input'));
  return result;
}

Object _show(Frac f) => f.d == BigInt.one ? '${f.n}' : Ratio('${f.n}', '${f.d}');

List<Object> polyParts(Poly p) {
  const sup = ['', '', '²', '³', '⁴', '⁵', '⁶', '⁷', '⁸', '⁹', '¹⁰', '¹¹', '¹²'];
  final out = <Object>[];
  for (var k = p.length - 1; k >= 0; k--) {
    var c = p[k];
    if (c.isZero) continue;
    final minus = c.n.isNegative;
    if (minus) c = -c;
    out.add(out.isEmpty ? (minus ? '−' : '') : (minus ? ' − ' : ' + '));
    if (k == 0 || c.n != BigInt.one || c.d != BigInt.one) out.add(_show(c));
    if (k > 0) out.add('x${sup[k]}');
  }
  return out.isEmpty ? ['0'] : out;
}

BigInt _sqrt(BigInt v) {
  if (v < _big(2)) return v;
  var x = BigInt.one << (v.bitLength ~/ 2 + 1);
  while (true) {
    final y = (x + v ~/ x) >> 1;
    if (y >= x) return x;
    x = y;
  }
}

/// Rational roots of ax² + bx + c, or null if there are none.
List<Frac>? _roots(Frac a, Frac b, Frac c) {
  final d = b * b - Frac.of(4) * a * c;
  if (d.n.isNegative) return null;
  final n = _sqrt(d.n), m = _sqrt(d.d);
  if (n * n != d.n || m * m != d.d) return null;
  final r = Frac(n, m), two = Frac.of(2) * a;
  return [(-b + r) / two, (-b - r) / two];
}

List<List<Object>> solve(String input) {
  final sides = input.split('=');
  if (sides.length != 2) throw FormatException(tr('Qor hal "="', 'Write one "="'));
  final p = _add(parsePoly(sides[0]),
      _mul([Frac.of(-1)], parsePoly(sides[1])));
  if (p.length == 1) {
    return [
      [p[0].isZero ? tr('x kasta waa xal', 'Every x is a solution') : tr('Xal ma leh', 'No solution')]
    ];
  }
  if (p.length == 2) {
    return [
      ['x = ', _show(-p[0] / p[1])]
    ];
  }
  if (p.length > 3) {
    throw FormatException(tr('Waxaa la xalliyaa ilaa x²', 'Solves up to x²'));
  }
  final a = p[2], b = p[1], c = p[0];
  final roots = _roots(a, b, c);
  if (roots != null) {
    return [
      for (final r in {for (final r in roots) r.toString(): r}.values)
        ['x = ', _show(r)]
    ];
  }
  final d = b * b - Frac.of(4) * a * c;
  if (d.n.isNegative) {
    return [
      [tr('Xal dhab ah (real) ma leh', 'No real solution')]
    ];
  }
  return [
    ['x = ', Ratio('−($b) ± √($d)', '2 × ($a)')]
  ];
}

/// Takes out the common factor, then splits a quadratic with rational roots.
List<Object> factorize(String input) {
  var p = parsePoly(input);
  if (p.length == 1) return polyParts(p);
  var lcm = BigInt.one;
  for (final c in p) {
    lcm = lcm * c.d ~/ lcm.gcd(c.d);
  }
  var content = BigInt.zero;
  for (final c in p) {
    content = content.gcd((c * Frac(lcm)).n);
  }
  var lead = Frac(content, lcm);
  if (p.last.n.isNegative) lead = -lead;
  p = [for (final c in p) c / lead];
  var k = 0;
  while (p[k].isZero) {
    k++;
  }
  p = p.sublist(k);
  final factors = <List<Object>>[];
  final roots = p.length == 3 ? _roots(p[2], p[1], p[0]) : null;
  if (roots != null) {
    for (final r in roots) {
      factors.add(polyParts([Frac(-r.n), Frac(r.d)]));
    }
  } else if (p.length > 1) {
    factors.add(polyParts(p));
  }
  final one = lead.n == BigInt.one && lead.d == BigInt.one;
  final minusOne = lead.n == -BigInt.one && lead.d == BigInt.one;
  return [
    if (minusOne) '−' else if (!one) _show(lead),
    if (k > 0) k == 1 ? 'x' : 'x^$k',
    for (final f in factors) ...['(', ...f, ')'],
  ];
}
