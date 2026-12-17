// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// dart:mirrors (available to `dart run`, not to compiled Flutter or AOT programs) gives the location of a function.
import 'dart:mirrors';

void someFunc() {
  print('someFunc called');
}

void main() {
  final fn = (reflect(someFunc) as ClosureMirror).function;
  final loc = fn.location!;
  print('Name of function : ${MirrorSystem.getName(fn.simpleName)}');
  print('Name of file     : ${loc.sourceUri.pathSegments.last}');
  print('Line number      : ${loc.line}');
}
