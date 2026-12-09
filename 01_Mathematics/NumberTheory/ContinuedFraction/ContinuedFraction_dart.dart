import 'dart:math';

num calc(Function fun, int n) {
  num temp = 0.0;
  for (int ni = n + 1; ni > 0; ni--) {
    var result = fun(ni);
    temp = result[1] / (result[0] + temp);
  }
  return fun(0)[0] + temp;
}

List<num> fsqrt2(int n) {
  return [n > 0 ? 2 : 1, 1];
}

List<num> fnapier(int n) {
  return [n > 0 ? n : 2, n > 1 ? n - 1 : 1];
}

List<num> fpi(int n) {
  return [n > 0 ? 6 : 3, pow(2 * n - 1, 2)];
}

void main() {
  print(calc(fsqrt2, 200).toStringAsPrecision(50));
  print(calc(fnapier, 200).toStringAsPrecision(50));
  print(calc(fpi, 200).toStringAsPrecision(50));
}
