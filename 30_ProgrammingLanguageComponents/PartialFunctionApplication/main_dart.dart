// Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
Function partial(Function f, Function g) => (List<int> x) => f(g, x);

List<int> fs(int Function(int) f, List<int> x) => [for (final a in x) f(a)];
int f1(int a) => a * 2;
int f2(int a) => a * a;

void main() {
  final fsf1 = partial(fs, f1);
  final fsf2 = partial(fs, f2);

  print(fsf1([1, 2, 3, 4]));
  print(fsf2([1, 2, 3, 4]));
}
