class MyClass {
  static int name2 = 2;
  int name1 = 0;

  MyClass() {
    this.name1 = 0;
  }

  void someMethod() {
    this.name1 = 1;
    MyClass.name2 = 3;
  }
}

MyClass myclass = MyClass();

class MyOtherClass {
  static int count = 0;
  String name;
  String gender;
  String? age;

  MyOtherClass(this.name, {this.gender = "Male", this.age}) {
    count += 1;
    if (age == null) {
      this.age = "-";
    }
  }

  // Dart does not have a destructor equivalent to Python's __del__.
  // Cleanup would need to be handled differently, possibly with a dispose method.
}

void main() {
  MyOtherClass person1 = MyOtherClass("John");
  print(
      "Name: ${person1.name}\tGender: ${person1.gender}\tAge: ${person1.age}");
  print("");
  MyOtherClass person2 = MyOtherClass("Jane", gender: "Female", age: "23");
  print(
      "Name: ${person2.name}\tGender: ${person2.gender}\tAge: ${person2.age}");
}
