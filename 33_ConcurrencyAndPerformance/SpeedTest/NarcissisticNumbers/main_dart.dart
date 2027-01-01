// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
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

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
class Fitting {
  static const parts = 4, partDigits = 15, maxDigits = parts * partDigits;
  static const partLimit = 1000000000000000;

  // What one of each digit in a part is worth: 10^14 to 1.
  static final _unit = Int64List.fromList([for (var i = 1; i <= partDigits; i++) power(10, partDigits - i)]);

  final _power = [for (var d = 0; d < 10; d++) Int64List(parts)];
  // One row for each digit, made once, so that the search creates no objects.
  final _totals = [for (var d = 0; d < 10; d++) Int64List(parts)];
  final _tops = [for (var d = 0; d < 10; d++) Int64List(parts)];
  final _seenBefore = [for (var d = 0; d < 11; d++) Int64List(10)];
  final _count = Int64List(10);
  final _found = <String>[]; // with zeros in front, so that sorting texts sorts numbers
  var _length = 0;

  // Sets result to sum + times * power.
  static void _add(Int64List sum, Int64List power, int times, Int64List result) {
    var carry = 0;
    for (var i = parts - 1; i >= 0; i--) {
      final value = sum[i] + power[i] * times + carry;
      carry = value ~/ partLimit;
      result[i] = value - carry * partLimit;
    }
  }

  static int _digitAt(Int64List sum, int place) => sum[place ~/ partDigits] ~/ _unit[place % partDigits] % 10;

  // Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
  // how often each digit is among them, and `small` how many of them are `digit` or less.
  // The sum so far is in _totals[digit].
  void _fill(int digit, int places, int fixed, int small) {
    final total = _totals[digit], top = _tops[digit], seen = _seenBefore[digit];
    _add(total, _power[digit], places, top);
    seen.setAll(0, _seenBefore[digit + 1]);
    final first = maxDigits - _length; // the place of the first digit; those before it must stay 0
    for (; fixed < maxDigits; fixed++) {
      final d = _digitAt(total, fixed);
      if (d != _digitAt(top, fixed)) break;
      if (fixed < first) {
        if (d != 0) return;
        continue;
      }
      if (d == 0 && fixed == first && _length > 1) return;
      seen[d]++;
      if (d > digit ? seen[d] > _count[d] : ++small > places) return;
    }
    if (fixed == maxDigits) {
      // The limits are equal, and every digit fits.
      _found.add(total.map((part) => part.toString().padLeft(partDigits, '0')).join());
      return;
    }
    small -= seen[digit];
    for (var times = seen[digit]; times <= places - small; times++) {
      _count[digit] = times;
      _add(total, _power[digit], times, _totals[digit - 1]);
      _fill(digit - 1, places - times, fixed, small);
    }
  }

  List<String> search(int maxLen) {
    final zero = Int64List(parts);
    for (final p in _power) {
      p[parts - 1] = 1;
    }
    for (_length = 1; _length <= maxLen; _length++) {
      for (var d = 0; d < 10; d++) {
        _add(zero, _power[d], d, _power[d]);
      }
      _fill(9, _length, 0, 0);
    }
    _found.sort();
    return [for (final text in _found) text.replaceFirst(RegExp('^0+(?=.)'), '')];
  }
}

void report(String name, List<Object> Function(int) search, int maxLen) {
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
  report('Combinations that still fit', (n) => Fitting().search(n), 15);
  report('Combinations that still fit', (n) => Fitting().search(n), 60);
}
