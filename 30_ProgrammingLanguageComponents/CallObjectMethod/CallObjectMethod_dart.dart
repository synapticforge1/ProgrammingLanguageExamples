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
