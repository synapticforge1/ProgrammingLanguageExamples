// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class MyClass {
  void instanceMethod(String s) {
    print(s);
  }

  static void staticMethod(String s) {
    print(s);
  }
}

void main() {
  var mc = MyClass();
  mc.instanceMethod("Hello instance world!");
  MyClass.staticMethod("Hello static world!");
}
