// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_py.py.
import 'dart:io';

String runner() {
  // StringBuffer avoids repeated concatenation.
  final sb = StringBuffer();
  for (var i = 1; i <= 1000000; i++) {
    sb.write(i);
    sb.write(' ');
  }
  return sb.toString();
}

void main() {
  final watch = Stopwatch()..start();
  final output = runner();
  watch.stop();

  // The string itself is not printed (about 6.9 MB); a summary read back from it is.
  final count = ' '.allMatches(output).length;
  final last = output.lastIndexOf(' ', output.length - 2) + 1;
  print('Built a string of $count numbers: ${output.length} characters');
  print('Last number: ${output.substring(last, output.length - 1)}');

  stderr.writeln('${watch.elapsedMicroseconds / 1000} milli-s');
}
