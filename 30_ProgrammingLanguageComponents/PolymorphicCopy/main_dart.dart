// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class T {
  String myValue = "I'm a T.";
  String classname() => runtimeType.toString();
  void speak() => print('${classname()} Hello $myValue');
  T clone() => T()..myValue = myValue;
}

class S1 extends T {
  @override
  void speak() => print('${classname()} Meow $myValue');
  @override
  T clone() => S1()..myValue = myValue;
}

class S2 extends T {
  @override
  void speak() => print('${classname()} Woof $myValue');
  @override
  T clone() => S2()..myValue = myValue;
}

void main() {
  print('creating initial objects of types S1, S2, and T');
  T a = S1();
  a.myValue = 'Green';
  a.speak();

  T b = S2();
  b.myValue = 'Blue';
  b.speak();

  T u = T();
  u.myValue = 'Purple';
  u.speak();

  print('Making copy of a as u, colors and types should match');
  u = a.clone();
  u.speak();
  a.speak();
  print("Assigning new color to u, A's color should be unchanged.");
  u.myValue = 'Orange';
  u.speak();
  a.speak();

  print('Assigning u to reference same object as b, colors and types should match');
  u = b;
  u.speak();
  b.speak();
  print("Assigning new color to u. Since u,b references same object b's color changes as well");
  u.myValue = 'Yellow';
  u.speak();
  b.speak();
}
