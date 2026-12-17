// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class MyClass {
  static int name2 = 2; // Class attribute

  int name1 = 0; // Instance attribute

  MyClass();

  void someMethod() {
    name1 = 1;
    MyClass.name2 = 3;
  }
}

class MyOtherClass {
  static int count = 0; // Population of MyOtherClass objects

  String name;
  String gender;
  String age;

  MyOtherClass(this.name, [this.gender = "Male", this.age = "-"]) {
    count += 1;
  }
}

void main() {
  final myclass = MyClass(); // class name, invoked as a constructor
  myclass.someMethod();

  final person1 = MyOtherClass("John");
  print("Name: ${person1.name}\tGender: ${person1.gender}\tAge: ${person1.age}");
  print("");

  final person2 = MyOtherClass("Jane", "Female", "23");
  print("Name: ${person2.name}\tGender: ${person2.gender}\tAge: ${person2.age}");
}
