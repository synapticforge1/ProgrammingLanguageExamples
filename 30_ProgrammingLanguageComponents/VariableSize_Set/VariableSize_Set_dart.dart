import 'dart:typed_data';

void main() {
  int i = 5;
  int r = '5'.codeUnitAt(0);
  double f = 5.0;
  // Complex numbers are not natively supported in Dart without a package.
  print("i: ${i.bitLength} bits");
  print("r: ${r.bitLength} bits");
  print("f: ${f.toString().length * 8} bits"); // Approximation

  int iMin = 5;
  int rMin = '5'.codeUnitAt(0);
  double fMin = 5.0;
  // Complex numbers are not natively supported in Dart without a package.
  print("iMin: ${iMin.bitLength} bits");
  print("rMin: ${rMin.bitLength} bits");
  print("fMin: ${fMin.toString().length * 8} bits"); // Approximation
}
