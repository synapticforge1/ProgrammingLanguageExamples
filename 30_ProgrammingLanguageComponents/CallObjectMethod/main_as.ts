// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class MyClass {
  instanceMethod(s: string): void {
    console.log(s);
  }

  static staticMethod(s: string): void {
    console.log(s);
  }
}

const mc = new MyClass();
mc.instanceMethod("Hello instance world!");
MyClass.staticMethod("Hello static world!");
