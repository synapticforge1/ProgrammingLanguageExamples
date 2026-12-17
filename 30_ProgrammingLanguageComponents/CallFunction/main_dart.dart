// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC solution calls empty functions; the shared functions are defined here and called with its forms.
// Dart has no variadic functions: a list argument stands in.
void fun1() => print('No arguments');

void fun2(int i) => print('One argument = $i');

void fun3({required int i, int j = 0}) => print('One required argument = $i, one optional argument = $j');

void fun4(List<int> v) => print('Variable number of arguments = $v');

int fun5(int i) => i * i;

int fun6(int i, int Function(int) f) => f(i);

double fun7(int i) => i / 2.0;

String Function(String) fun8(String x) => (y) => x + ' ' + y;

void main() {
  fun1(); // no arguments
  fun2(2); // fixed number of arguments, one here
  fun3(i: 3); // optional argument, default value used here
  fun4([4, 5, 6]); // variable number of arguments (a list)
  fun3(j: 8, i: 7); // named arguments
  final b = false;
  if (b) {
    fun1();
  } else {
    fun2(9); // statement context
  }
  print(1 + fun6(4, fun5) + 3); // first class context within an expression
  print(fun5(5)); // obtaining return value
  print(2.6.round()); // built-in function
  fun1(); // subroutine (void)
  print(fun7(11));
  print(fun8('Hello')('world')); // partial application by closure
}
