// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class RecursiveFunc<T, R> {
  final R Function(T) Function(RecursiveFunc<T, R>) p;
  RecursiveFunc(this.p);
}

R Function(T) y<T, R>(R Function(T) Function(R Function(T)) f) {
  final rec = RecursiveFunc<T, R>((r) => f((x) => r.p(r)(x)));
  return rec.p(rec);
}

int Function(int) fac(int Function(int) f) => (x) => x <= 1 ? 1 : x * f(x - 1);

int Function(int) fib(int Function(int) f) => (x) => x <= 2 ? 1 : f(x - 1) + f(x - 2);

void main() {
  print('Factorial(1..10)   : ${[for (var i = 1; i <= 10; i++) y(fac)(i)].join('  ')}');
  print('Fibonacci(1..10)   : ${[for (var i = 1; i <= 10; i++) y(fib)(i)].join('  ')}');
}
