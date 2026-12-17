// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;

class MyClass {
    static void staticMethod(string s) {
        writeln(s);
    }

    void dynamicMethod(string s) { // Virtual method.
        writeln(s);
    }
}

void main() {
    // Instance method call:
    auto d = new MyClass;
    d.dynamicMethod("Hello instance world!");
    // Static method call:
    MyClass.staticMethod("Hello static world!");
}
