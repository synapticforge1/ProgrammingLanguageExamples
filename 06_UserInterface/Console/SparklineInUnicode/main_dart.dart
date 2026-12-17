// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:convert';
import 'dart:io';

const bar = '▁▂▃▄▅▆▇█';

String sparkline(List<double> numbers) {
  final mn = numbers.reduce((a, b) => a < b ? a : b);
  final mx = numbers.reduce((a, b) => a > b ? a : b);
  final extent = mx - mn;
  final sb = StringBuffer();
  for (final n in numbers) {
    var i = ((n - mn) / extent * bar.length).toInt();
    if (i > bar.length - 1) i = bar.length - 1;
    sb.write(bar[i]);
  }
  return sb.toString();
}

void main() {
  stdout.encoding = utf8;
  for (final line in [
    '0 0 1 1',
    ' 0 1 19 20',
    ' 0 999 4000 4999 7000 7999',
    '1 2 3 4 5 6 7 8 7 6 5 4 3 2 1',
    '1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 ',
  ]) {
    print('\nNumbers: $line');
    final numbers = line.trim().split(RegExp(r'[\s,]+')).map(double.parse).toList();
    final mn = numbers.reduce((a, b) => a < b ? a : b);
    final mx = numbers.reduce((a, b) => a > b ? a : b);
    print('  min: ${mn.toStringAsFixed(6)}; max: ${mx.toStringAsFixed(6)}');
    print('  ${sparkline(numbers)}');
  }
}
