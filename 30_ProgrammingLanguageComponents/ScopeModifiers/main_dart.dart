// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Dart cannot name a top-level variable that a local hides, so scoped_global calls a top-level function. Task text: GFDL 1.3. See ATTRIBUTION.md.
String x = 'From global scope';

String globalX() => x;

void outerfunc() {
  String x = 'From scope at outerfunc';

  String scopedLocal() {
    String x = 'scope local';
    return 'scoped_local scope gives x = ' + x;
  }
  print(scopedLocal());

  String scopedNonlocal() => 'scoped_nonlocal scope gives x = ' + x;
  print(scopedNonlocal());

  String scopedGlobal() => 'scoped_global scope gives x = ' + globalX();
  print(scopedGlobal());

  String scopedNotdefinedlocally() => 'scoped_notdefinedlocally scope gives x = ' + x;
  print(scopedNotdefinedlocally());
}

void main() {
  outerfunc();
}
