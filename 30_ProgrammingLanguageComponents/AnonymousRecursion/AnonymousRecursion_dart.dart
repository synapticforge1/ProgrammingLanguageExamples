int? fib(int n) {
  int actualFib(int n) {
    if (n < 2) {
      return n;
    } else {
      return actualFib(n - 1) + actualFib(n - 2);
    }
  }

  if (n < 0) {
    return null;
  } else {
    return actualFib(n);
  }
}

void main() {
  print('Fib(-1) = ${fib(-1)}');
  print('Fib(0) = ${fib(0)}');
  print('Fib(1) = ${fib(1)}');
  print('Fib(2) = ${fib(2)}');
  print('Fib(3) = ${fib(3)}');
  print('Fib(4) = ${fib(4)}');
  print('Fib(5) = ${fib(5)}');
  print('Fib(10) = ${fib(10)}');
}
