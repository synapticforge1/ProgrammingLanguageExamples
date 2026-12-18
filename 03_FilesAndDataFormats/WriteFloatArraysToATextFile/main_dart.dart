// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Transliterated from main_kt.kt (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_dart/ (D82); formatG builds C's %g from toStringAsExponential; removal retries (Windows can briefly hold a deleted file).
import 'dart:io';
import 'dart:math';

// Windows can briefly hold a deleted file, so removal retries.
void removeWork(Directory work) {
  for (var i = 0; i < 50; i++) {
    try {
      if (work.existsSync()) work.deleteSync(recursive: true);
    } on FileSystemException {}
    if (gone(work)) return;
    sleep(const Duration(milliseconds: 20));
  }
  throw FileSystemException('cannot remove', work.path);
}

// While a delete is pending, Windows can refuse even the existence check: count that as "still there".
bool gone(Directory d) {
  try {
    return !d.existsSync();
  } on FileSystemException {
    return false;
  }
}

String strip(String s) =>
    s.contains('.') ? s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '') : s;

// C's %.{prec}g: prec significant digits, trailing zeros dropped, exponent form below 1e-4 or from 10^prec.
String formatG(double v, int prec) {
  final parts = v.toStringAsExponential(prec - 1).split('e');
  final exp = int.parse(parts[1]);
  if (exp < -4 || exp >= prec) {
    final a = exp.abs();
    return strip(parts[0]) + 'e' + (exp < 0 ? '-' : '+') + (a < 10 ? '0' : '') + '$a';
  }
  return strip(v.toStringAsFixed(prec - 1 - exp));
}

void main() {
  final work = Directory('work_dart');
  removeWork(work);
  work.createSync(recursive: true);
  final x = [1.0, 2.0, 3.0, 1e11];
  final y = x.map(sqrt).toList();
  const xp = 3;
  const yp = 5;
  final sb = StringBuffer();
  for (var i = 0; i < x.length; i++) {
    sb.write(formatG(x[i], xp) + '\t' + formatG(y[i], yp) + '\n');
  }
  File('work_dart/sqrt.dat').writeAsStringSync(sb.toString());
  // check: read the file back and print it
  stdout.write(File('work_dart/sqrt.dat').readAsStringSync());
  removeWork(work);
}
