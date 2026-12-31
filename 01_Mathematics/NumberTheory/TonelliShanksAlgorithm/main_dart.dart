// Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: int becomes BigInt (the 50-digit test case overflows 64 bits), and the output is main_py.py's.
class Pair {
  final BigInt n;
  final BigInt p;

  Pair(String n, String p) : n = BigInt.parse(n), p = BigInt.parse(p);
}

class Solution {
  final BigInt root1;
  final BigInt root2;
  final bool isSquare;

  Solution(this.root1, this.root2, this.isSquare);
}

BigInt multiplyModulus(BigInt a, BigInt b, BigInt modulus) {
  a %= modulus;
  b %= modulus;
  if (b < a) {
    var temp = a;
    a = b;
    b = temp;
  }

  BigInt result = BigInt.zero;
  while (a > BigInt.zero) {
    if (a.isOdd) {
      result = (result + b) % modulus;
    }
    b = (b << 1) % modulus;
    a >>= 1;
  }
  return result;
}

BigInt powerModulus(BigInt base, BigInt exponent, BigInt modulus) {
  if (modulus == BigInt.one) return BigInt.zero;

  base %= modulus;
  BigInt result = BigInt.one;
  while (exponent > BigInt.zero) {
    if (exponent.isOdd) {
      result = multiplyModulus(result, base, modulus);
    }
    base = multiplyModulus(base, base, modulus);
    exponent >>= 1;
  }
  return result;
}

BigInt legendre(BigInt a, BigInt p) {
  return powerModulus(a, (p - BigInt.one) ~/ BigInt.two, p);
}

Solution tonelliShanks(BigInt n, BigInt p) {
  if (legendre(n, p) != BigInt.one) {
    return Solution(BigInt.zero, BigInt.zero, false);
  }

  // Factor out powers of 2 from p - 1
  BigInt q = p - BigInt.one;
  int s = 0;
  while (q.isEven) {
    q ~/= BigInt.two;
    s += 1;
  }

  if (s == 1) {
    BigInt result = powerModulus(n, (p + BigInt.one) ~/ BigInt.from(4), p);
    return Solution(result, p - result, true);
  }

  // Find a non-square z such that (z | p) = -1
  BigInt z = BigInt.two;
  while (legendre(z, p) != p - BigInt.one) {
    z += BigInt.one;
  }

  BigInt c = powerModulus(z, q, p);
  BigInt t = powerModulus(n, q, p);
  int m = s;
  BigInt result = powerModulus(n, (q + BigInt.one) ~/ BigInt.two, p);

  while (t != BigInt.one) {
    int i = 1;
    BigInt zTemp = multiplyModulus(t, t, p);
    while (zTemp != BigInt.one && i < m - 1) {
      i += 1;
      zTemp = multiplyModulus(zTemp, zTemp, p);
    }

    BigInt b = powerModulus(c, BigInt.one << (m - i - 1), p);
    c = multiplyModulus(b, b, p);
    t = multiplyModulus(t, c, p);
    m = i;
    result = multiplyModulus(result, b, p);
  }

  return Solution(result, p - result, true);
}

void main() {
  final List<Pair> tests = [
    Pair('10', '13'),
    Pair('56', '101'),
    Pair('1030', '10009'),
    Pair('44402', '100049'),
    Pair('665820697', '1000000009'),
    Pair('881398088036', '1000000000039'),
    Pair('41660815127637347468140745042827704103445750172002',
        '100000000000000000000000000000000000000000000000577'),
  ];

  for (final test in tests) {
    final solution = tonelliShanks(test.n, test.p);
    print('n = ${test.n} p = ${test.p}');
    if (solution.isSquare) {
      print('\t  roots : ${solution.root1} ${solution.root2}');
    } else {
      print('\t  no solution exists');
    }
  }
}
