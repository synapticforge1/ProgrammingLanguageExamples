// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC required init() and copy() building the copy with type(of: self)() are kept (the RC code used the
// old dynamicType and println); T, S1 and S2 of the shared program replace T and S.
class T {
  var myValue = "I'm a T."
  required init() { } // constructor used in polymorphic initialization must be "required"
  func name() -> String { return "T" }
  func speak() {
    print(name(), "Hello", myValue)
  }
  func copy() -> T {
    let newObj : T = type(of: self).init() // call an appropriate constructor here
    newObj.myValue = myValue // copy data into newObj
    return newObj
  }
}

class S1 : T {
  override func name() -> String { return "S1" }
  override func speak() {
    print(name(), "Meow", myValue)
  }
}

class S2 : T {
  override func name() -> String { return "S2" }
  override func speak() {
    print(name(), "Woof", myValue)
  }
}

print("creating initial objects of types S1, S2, and T")
let a : T = S1()
a.myValue = "Green"
a.speak()

let b : T = S2()
b.myValue = "Blue"
b.speak()

var u : T = T()
u.myValue = "Purple"
u.speak()

print("Making copy of a as u, colors and types should match")
u = a.copy()
u.speak()
a.speak()
print("Assigning new color to u, A's color should be unchanged.")
u.myValue = "Orange"
u.speak()
a.speak()

print("Assigning u to reference same object as b, colors and types should match")
u = b
u.speak()
b.speak()
print("Assigning new color to u. Since u,b references same object b's color changes as well")
u.myValue = "Yellow"
u.speak()
b.speak()
