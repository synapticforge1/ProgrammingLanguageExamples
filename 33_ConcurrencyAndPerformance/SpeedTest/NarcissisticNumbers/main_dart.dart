// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The results go to stdout, the times to stderr.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

// With two whole numbers, Dart's pow gives a whole number.
int power(int base, int exponent) => pow(base, exponent) as int;

Int64List digitPowers(int length) => Int64List.fromList([for (var d = 0; d < 10; d++) power(d, length)]);

// Tests every number; takes the digits off with division and looks their powers up in a table.
List<int> byDivision(int maxLen) {
  final found = <int>[];
  for (var length = 1; length <= maxLen; length++) {
    final powers = digitPowers(length);
    final end = power(10, length);
    for (var n = length == 1 ? 0 : end ~/ 10; n < end; n++) {
      var total = 0;
      for (var rest = n; rest > 0; rest ~/= 10) {
        total += powers[rest % 10];
      }
      if (total == n) found.add(n);
    }
  }
  return found;
}

// Tests every number; reads the digits from its text and computes each power again.
List<int> byText(int maxLen) {
  final found = <int>[];
  final end = power(10, maxLen);
  for (var n = 0; n < end; n++) {
    final text = n.toString();
    var total = 0;
    for (final c in text.codeUnits) {
      total += power(c - 48, text.length); // 48 is the code of '0'
    }
    if (total == n) found.add(n);
  }
  return found;
}

// Tries each combination of digits once: a sum is narcissistic when its own digits are the combination that made it.
// Unlike Python, this picks how often each digit occurs, and keeps the ten counts in one int, 4 bits per digit. A table
// gives the counts of three digits at a time, so the check is five additions and one comparison, without a branch per digit.
class Combinations {
  static const maxLength = 15; // the largest count that fits in 4 bits
  final _countsOf = Int64List.fromList([for (var i = 0; i < 1000; i++) _one(i ~/ 100) + _one(i ~/ 10 % 10) + _one(i % 10)]);
  final _found = <int>[];
  var _powers = Int64List(10);
  var _low = 0, _high = 0; // the sums with the right number of digits: _low <= total < _high

  // The digit `d`, counted once.
  static int _one(int d) => 1 << (4 * d);

  void _check(int total, int counts) {
    if (total < _low || total >= _high) return;
    var seen = 0;
    var rest = total;
    for (var i = 0; i < maxLength; i += 3) {
      seen += _countsOf[rest % 1000];
      rest ~/= 1000;
    }
    if (seen == counts) _found.add(total);
  }

  // Fills `places` more places with the digits from `digit` down to 0.
  void _extend(int digit, int places, int total, int counts) {
    if (digit == 0) {
      _check(total, counts + places); // zeros add nothing to the sum
      return;
    }
    for (var left = places; left >= 0; left--) {
      _extend(digit - 1, left, total, counts);
      total += _powers[digit];
      counts += _one(digit);
    }
  }

  List<int> search(int maxLen) {
    for (var length = 1; length <= maxLen; length++) {
      _powers = digitPowers(length);
      _high = power(10, length);
      _low = length == 1 ? 0 : _high ~/ 10;
      _extend(9, length, 0, maxLength - length); // the check always reads 15 digits, so count the leading zeros too
    }
    return _found..sort();
  }
}

void report(String name, List<int> Function(int) search, int maxLen) {
  final watch = Stopwatch()..start();
  final found = search(maxLen);
  final ms = watch.elapsedMicroseconds / 1000;
  print('$name, up to $maxLen digits: ${found.length} found');
  print(found.join(' '));
  stderr.writeln('$name, up to $maxLen digits: ${ms.toStringAsFixed(3)} ms');
}

void main() {
  report('Every number, by division', byDivision, 6);
  report('Every number, by text', byText, 6);
  report('Each combination of digits', (n) => Combinations().search(n), 6);
  report('Each combination of digits', (n) => Combinations().search(n), 15);
}
