// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart's noSuchMethod is the hook for a call the class does not support; the object must be typed dynamic.
class Example {
  void foo() => print('this is foo');
  void bar() => print('this is bar');

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final s = invocation.memberName.toString(); // Symbol("grill")
    print('tried to handle unknown method ${s.substring(8, s.length - 2)}');
    final args = invocation.positionalArguments;
    if (args.isNotEmpty) {
      print("it had arguments: ('${args.join("', '")}'${args.length == 1 ? ',' : ''})");
    }
    return null;
  }
}

void main() {
  dynamic example = Example();
  example.foo();
  example.bar();
  example.grill();
  example.ding('dong');
}
