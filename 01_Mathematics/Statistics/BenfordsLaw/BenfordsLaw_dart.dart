import 'dart:math' as math;

Iterable<double> expected =
    List.generate(9, (i) => math.log(1 + 1 / (i + 1)) / math.ln10);

Iterable<int> fib() sync* {
  int a = 1, b = 1;
  while (true) {
    yield a;
    int temp = a;
    a = b;
    b = temp + b;
  }
}

Iterable<int> powerOfThrees() sync* {
  int k = 0;
  while (true) {
    yield math.pow(3, k).toInt();
    k++;
  }
}

Iterable<int> heads(Iterable<int> s) sync* {
  for (var a in s) {
    yield int.parse(a.toString()[0]);
  }
}

void showDist(String title, Iterable<int> s) {
  var c = Map();
  s.forEach((d) => c[d] = (c[d] ?? 0) + 1);
  int size = c.values.reduce((sum, current) => sum + current);
  List<double> res = List.generate(9, (i) => c[i + 1] / size);
  print("\n$title Benfords deviation");
  for (int i = 0; i < res.length; i++) {
    print(
        "${(res[i] * 100).toStringAsFixed(1)}% ${(expected.elementAt(i) * 100).toStringAsFixed(1)}%  ${((res[i] - expected.elementAt(i)).abs() * 100).toStringAsFixed(1)}%");
  }
}

Iterable<int> rand1000() sync* {
  var rng = math.Random();
  while (true) {
    yield rng.nextInt(9999) + 1;
  }
}

void main() {
  showDist("fibbed", heads(fib()).take(1000));
  showDist("threes", heads(powerOfThrees()).take(1000));
  showDist("random", heads(rand1000()).take(10000));
}
