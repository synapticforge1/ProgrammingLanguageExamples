// Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
// Transliterated from main_java.java (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string get_zeckendorf(int n) {
  if (n == 0)
    return "0";
  int[] fib_numbers = {1};
  int next_fib = 2;
  while (next_fib <= n) {
    fib_numbers += next_fib;
    next_fib += fib_numbers[fib_numbers.length - 2];
  }
  var sb = new StringBuilder();
  for (int i = fib_numbers.length - 1; i >= 0; i--) {
    int fib_number = fib_numbers[i];
    sb.append((fib_number <= n) ? "1" : "0");
    if (fib_number <= n)
      n -= fib_number;
  }
  return sb.str;
}

// The distinct Fibonacci numbers from the first one >= n down to 1.
string multipliers(int n) {
  int[] fib_numbers = {1};
  int next_fib = 2;
  while (fib_numbers[fib_numbers.length - 1] < n) {
    fib_numbers += next_fib;
    next_fib += fib_numbers[fib_numbers.length - 2];
  }
  var sb = new StringBuilder("[");
  for (int i = fib_numbers.length - 1; i >= 0; i--)
    sb.append_printf("%d%s", fib_numbers[i], i > 0 ? ", " : "]");
  return sb.str;
}

void main() {
  print("Fibonacci digit multipliers: %s\n", multipliers(20));
  for (int i = 0; i <= 20; i++)
    print("%3d: %8s\n", i, get_zeckendorf(i));
}
