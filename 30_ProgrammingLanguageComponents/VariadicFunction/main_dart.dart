// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart has no variadic parameters: printAll takes one List, and the call site builds the list.
void printAll(List<String> things) {
  for (final x in things) {
    print(x);
  }
}

void main() {
  printAll(["Mary", "had", "a", "little", "lamb"]);
  var args = ["Rosetta", "Code", "Is", "Awesome!"];
  printAll(args);
}
