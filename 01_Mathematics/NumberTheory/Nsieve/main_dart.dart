// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
import 'dart:typed_data';

void nsieve(int n) {
  var count = 0;
  final flags = Uint8List(n);
  for (var i = 2; i < n; i++) {
    if (flags[i] == 0) {
      count++;
      for (var j = i << 1; j < n; j += i) {
        flags[j] = 1;
      }
    }
  }
  print('Primes up to ${n.toString().padLeft(8)} ${count.toString().padLeft(8)}');
}

void main(List<String> args) {
  final n = args.isNotEmpty ? int.parse(args[0]) : 4;
  for (var i = 0; i < 3; i++) {
    nsieve(10000 << (n - i));
  }
}
