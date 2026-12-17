// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
class MyClass {

  // stored property
  var variable: Int

  /**
   * The constructor
   */
  init() {
    self.variable = 42
  }

  /**
   * A method
   */
  func someMethod() {
    self.variable = 1
  }
}

// The shared second class: a population counter, a name, a gender and an age.
class MyOtherClass {
  static var count = 0  // Population of MyOtherClass objects
  let name: String
  let gender: String
  let age: String

  init(_ name: String, gender: String = "Male", age: String = "-") {
    MyOtherClass.count += 1
    self.name = name
    self.gender = gender
    self.age = age
  }
}

let obj = MyClass()
obj.someMethod()

let person1 = MyOtherClass("John")
print("Name: \(person1.name)\tGender: \(person1.gender)\tAge: \(person1.age)")
print()

let person2 = MyOtherClass("Jane", gender: "Female", age: "23")
print("Name: \(person2.name)\tGender: \(person2.gender)\tAge: \(person2.age)")
