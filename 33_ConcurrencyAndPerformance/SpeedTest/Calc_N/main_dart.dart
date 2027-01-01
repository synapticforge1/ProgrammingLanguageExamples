// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_rs.rs.
import 'dart:io';
import 'dart:isolate';

int partial(int n, int a1) {
  var acc = 0;
  final r1 = n - a1;
  for (var a2 = a1; a2 <= r1 ~/ 7; a2++) {
    final r2 = r1 - a2;
    final x2 = a1 ^ a2;
    for (var a3 = a2; a3 <= r2 ~/ 6; a3++) {
      final r3 = r2 - a3;
      final x3 = x2 ^ a3;
      for (var a4 = a3; a4 <= r3 ~/ 5; a4++) {
        final r4 = r3 - a4;
        final x4 = x3 ^ a4;
        for (var a5 = a4; a5 <= r4 ~/ 4; a5++) {
          final r5 = r4 - a5;
          final x5 = x4 ^ a5;
          for (var a6 = a5; a6 <= r5 ~/ 3; a6++) {
            final r6 = r5 - a6;
            final x6 = x5 ^ a6;
            for (var a7 = a6; a7 <= r6 ~/ 2; a7++) {
              final a8 = r6 - a7;
              acc += x6 ^ a7 ^ a8;
            }
          }
        }
      }
    }
  }
  return acc;
}

// One isolate per CPU core; isolate k takes a1 = 1 + k, 1 + k + cores, ...
int partialSum(List<int> args) {
  final n = args[0], first = args[1], step = args[2];
  var sum = 0;
  for (var a1 = first; a1 <= n ~/ 8; a1 += step) {
    sum += partial(n, a1);
  }
  return sum;
}

Future<void> calcN(int n) async {
  final sw = Stopwatch()..start();
  final cores = Platform.numberOfProcessors;
  final parts = await Future.wait([
    for (var k = 0; k < cores; k++) Isolate.run(() => partialSum([n, 1 + k, cores])),
  ]);
  final total = parts.fold(0, (a, b) => a + b);
  print('n = $n, ans = $total');
  stderr.writeln('n = $n, cost = ${(sw.elapsedMicroseconds / 1e6).toStringAsFixed(6)}s');
}

Future<void> main() async {
  for (final n in [100, 160, 300, 400, 500, 600]) {
    await calcN(n);
  }
}
