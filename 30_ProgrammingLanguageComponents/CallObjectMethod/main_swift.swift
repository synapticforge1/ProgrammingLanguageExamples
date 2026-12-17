// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
class MyClass {
    static func staticMethod(_ s: String) { print(s) }
    func instanceMethod(_ s: String) { print(s) }
}

// Instance
let myInstance = MyClass()
myInstance.instanceMethod("Hello instance world!")
// Class
MyClass.staticMethod("Hello static world!")
