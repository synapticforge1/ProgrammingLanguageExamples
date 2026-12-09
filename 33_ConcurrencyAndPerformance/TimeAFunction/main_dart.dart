// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';
import 'dart:math';

const reps = 10000;
int sink = 0;

void nothing() {}

int identity(int x) => x;

List<int> qsort(List<int> l) {
  if (l.length <= 1) return l;
  var lt = l.skip(1).where((y) => y < l[0]).toList();
  var ge = l.skip(1).where((y) => y >= l[0]).toList();
  return [...qsort(lt), l[0], ...qsort(ge)];
}

// microseconds per call of f, measured with a Stopwatch
double usec(void Function() f) {
  final sw = Stopwatch()..start();
  for (var i = 0; i < reps; i++) {
    f();
  }
  sw.stop();
  return sw.elapsedMicroseconds / reps;
}

void report(String label, void Function() f) {
  stderr.writeln('$label takes ${usec(f)} microseconds per call');
}

void main() {
  print('nothing() -> none');
  report('nothing()', () => nothing());
  print('identity(1) -> ${identity(1)}');
  report('identity(1)', () => sink += identity(1));
  print('pow(2, 30) -> ${pow(2, 30)}');
  report('pow(2, 30)', () => sink += pow(2, 30).toInt());
  for (var n = 0; n < 10; n++) {
    print('qsort(range($n)) -> ${qsort(List.generate(n, (i) => i))}');
    report('qsort(range($n))', () => sink += qsort(List.generate(n, (i) => i)).length);
  }
}
