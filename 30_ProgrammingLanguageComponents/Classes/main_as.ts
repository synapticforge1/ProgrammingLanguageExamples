// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class MyClass {
  static name2: i32 = 2; // Class attribute
  name1: i32 = 0; // Instance attribute

  some_method(): void {
    this.name1 = 1;
    MyClass.name2 = 3;
  }
}

class MyOtherClass {
  static count: i32 = 0; // Population of MyOtherClass objects
  name: string;
  gender: string;
  age: string;

  constructor(name: string, gender: string = "Male", age: string = "-") {
    MyOtherClass.count += 1;
    this.name = name;
    this.gender = gender;
    this.age = age;
  }
}

const myclass = new MyClass(); // class name, invoked as a constructor
myclass.some_method();

const person1 = new MyOtherClass("John");
console.log("Name: " + person1.name + "\tGender: " + person1.gender + "\tAge: " + person1.age);
console.log("");

const person2 = new MyOtherClass("Jane", "Female", "23");
console.log("Name: " + person2.name + "\tGender: " + person2.gender + "\tAge: " + person2.age);
