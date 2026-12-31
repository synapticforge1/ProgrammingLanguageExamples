// Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart has no complex type, so a small class holds the two parts.
import 'dart:math';

class Complex {
  final double re, im;
  const Complex(this.re, this.im);
  Complex operator +(Complex o) => Complex(re + o.re, im + o.im);
  Complex operator -(Complex o) => Complex(re - o.re, im - o.im);
  Complex operator *(Complex o) => Complex(re * o.re - im * o.im, re * o.im + im * o.re);
  double abs() => sqrt(re * re + im * im);
}

// e^(i * angle)
Complex expi(double angle) => Complex(cos(angle), sin(angle));

List<Complex> fft(List<Complex> x) {
  final N = x.length;
  if (N <= 1) return x;
  final even = fft([for (var i = 0; i < N; i += 2) x[i]]);
  final odd = fft([for (var i = 1; i < N; i += 2) x[i]]);
  final T = [for (var k = 0; k < N ~/ 2; k++) expi(-2 * pi * k / N) * odd[k]];
  return [
    for (var k = 0; k < N ~/ 2; k++) even[k] + T[k],
    for (var k = 0; k < N ~/ 2; k++) even[k] - T[k],
  ];
}

void main() {
  final x = [1.0, 1.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0].map((v) => Complex(v, 0)).toList();
  print(fft(x).map((f) => f.abs().toStringAsFixed(3)).join(' '));
}
