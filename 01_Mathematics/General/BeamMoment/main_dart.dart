// Original example from this collection (not a Rosetta Code task): Beam moment
// Transliterated from main_py.py.
// The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
double mom(double w, double l) {
  return w * l * l / 8;
}

void main() {
  for (final (w, l) in [(100.0, 10.0), (20.0, 6.0), (12.5, 4.0), (1.5, 0.5)]) {
    print('w = ${w.toStringAsFixed(6)}, l = ${l.toStringAsFixed(6)}: '
        'moment = ${mom(w, l).toStringAsFixed(6)}');
  }
}
