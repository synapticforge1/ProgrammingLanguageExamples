// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Transliterated from main_ts.ts (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// ignore_for_file: unused_local_variable

@pragma('vm:never-inline')
int add(int a, int b) => a + b;

@pragma('vm:prefer-inline')
int sub(int a, int b) => a - b;

@Deprecated('use add')
int oldAdd(int a, int b) => a + b;

void main() {
  print("@pragma('vm:never-inline') add(2, 3) = ${add(2, 3)}");
  print("@pragma('vm:prefer-inline') sub(5, 3) = ${sub(5, 3)}");
  // ignore: deprecated_member_use_from_same_package
  print("@Deprecated oldAdd(2, 3) = ${oldAdd(2, 3)} (analyzer warning silenced by // ignore:)");
  var unused = 1; // covered by ignore_for_file at the top
  print("ignore_for_file covered an unused local variable");
}
