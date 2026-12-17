// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
class MyClass {
  instanceMethod(s) {
    console.log(s);
  }

  static staticMethod(s) {
    console.log(s);
  }
}

const x = new MyClass();
x.instanceMethod("Hello instance world!");
MyClass.staticMethod("Hello static world!");
