// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:math';

const suffixes = ['', 'K', 'M', 'G', 'T', 'P', 'E', 'Z', 'Y', 'X', 'W', 'V', 'U', 'googol'];

String suffize(String num, [int? digits, int base = 10]) {
  final exponentDistance = base == 2 ? 10 : 3;
  num = num.trim().replaceAll(',', '');
  final numSign = (num[0] == '+' || num[0] == '-') ? num[0] : '';
  double value = double.parse(num).abs();

  int suffixIndex = 0;
  if (base == 10 && value >= 1e100) {
    suffixIndex = 13;
    value /= 1e100;
  } else if (value > 1) {
    final magnitude = (log(value) / log(base)).floor();
    suffixIndex = min((magnitude / exponentDistance).floor(), 12);
    value /= pow(base, exponentDistance * suffixIndex);
  }

  String numStr;
  if (digits != null) {
    numStr = value.toStringAsFixed(digits);
  } else {
    numStr = value.toStringAsFixed(3);
    numStr = numStr.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.+$'), '');
  }
  return numSign + numStr + suffixes[suffixIndex] + (base == 2 ? 'i' : '');
}

void main() {
  final tests = <(String, int?, int?)>[
    ('87,654,321', null, null),
    ('-998,877,665,544,332,211,000', 3, null),
    ('+112,233', 0, null),
    ('16,777,216', 1, null),
    ('456,789,100,000,000', 2, null),
    ('456,789,100,000,000', 2, 10),
    ('456,789,100,000,000', 5, 2),
    ('456,789,100,000.000e+00', 0, 10),
    ('+16777216', null, 2),
    ('1.2e101', null, null),
  ];
  for (final (num, digits, base) in tests) {
    var label = num;
    if (digits != null || base != null) label += ' ${digits ?? 'None'}';
    if (base != null) label += ' $base';
    print('$label : ${suffize(num, digits, base ?? 10)}');
  }
}
