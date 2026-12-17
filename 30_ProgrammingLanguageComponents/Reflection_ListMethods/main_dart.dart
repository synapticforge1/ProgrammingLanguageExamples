// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Transliterated from main_kt.kt (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Uses dart:mirrors (available with `dart run`). Dart has only public and library-private (leading underscore) members, so
// myInternalMethod and myProtectedMethod are public; Object's own methods are left out; names are sorted.
import 'dart:mirrors';

class MySuperClass {
  void mySuperClassMethod() {}
}

class MyClass extends MySuperClass {
  void myPublicMethod() {}
  void myInternalMethod() {}
  void myProtectedMethod() {}
  void _myPrivateMethod() {}
}

void main() {
  var methods = <String, String>{};
  ClassMirror? c = reflectClass(MyClass);
  while (c != null && c.reflectedType != Object) {
    for (var d in c.declarations.values) {
      if (d is MethodMirror && d.isRegularMethod) {
        methods[MirrorSystem.getName(d.simpleName)] = d.isPrivate ? 'private' : 'public';
      }
    }
    c = c.superclass;
  }
  print('List of methods declared in MyClass and its superclasses:\n');
  for (var name in methods.keys.toList()..sort()) {
    print('$name, ${methods[name]}');
  }
}
