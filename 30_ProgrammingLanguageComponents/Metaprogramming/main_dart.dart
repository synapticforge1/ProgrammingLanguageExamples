// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Transliterated from main_kt.kt (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart has no macros (the macros feature was cancelled in 2025) and no eval. Its conventional metaprogramming is
// code generation by build_runner, which cannot run here; the program emulates a generator by building the source
// text of a class and printing it. Extension methods stand in for the Kotlin infix function.
import 'dart:math' as math;

extension Pwr on double {
  double pwr(double exp) => math.pow(this, exp).toDouble();
}

extension Shout on String {
  String get shout => '${toUpperCase()}!';
}

/// The "generator": returns the Dart source of a data class for the given field names.
String generateDataClass(String name, List<String> fields) {
  final b = StringBuffer('class $name {\n');
  for (final f in fields) {
    b.writeln('  final int $f;');
  }
  b.writeln('  const $name(${fields.map((f) => 'this.$f').join(', ')});');
  b.write('}');
  return b.toString();
}

void main() {
  print(2.0.pwr(8.0));
  print('hello'.shout);
  print(generateDataClass('Point', ['x', 'y']));
}
