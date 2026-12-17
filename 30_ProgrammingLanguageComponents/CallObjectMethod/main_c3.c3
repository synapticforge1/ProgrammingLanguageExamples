// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct MyClass {
    int unused;
}

// a method: the receiver comes first, and the call is mc.instanceMethod(...)
fn void MyClass.instanceMethod(&self, String s) {
    io::printn(s);
}

// no receiver: a static function
fn void staticMethod(String s) {
    io::printn(s);
}

fn void main() {
    MyClass mc;
    mc.instanceMethod("Hello instance world!");
    staticMethod("Hello static world!");
}
