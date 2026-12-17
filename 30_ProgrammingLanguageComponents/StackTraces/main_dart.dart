// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Prints StackTrace.current with each file URI reduced to its base file name; the "dart:" frames of the VM's isolate start-up are left out because they vary by SDK. See ATTRIBUTION.md.
void inner() {
  for (final line in StackTrace.current.toString().trim().split('\n')) {
    if (line.contains('(dart:')) continue;
    print(line.replaceAllMapped(RegExp(r'\(.*[/\\]([^/\\]+)\)'), (m) => '(${m[1]})'));
  }
}

void middle() => inner();

void outer() => middle();

void main() {
  outer();
}
