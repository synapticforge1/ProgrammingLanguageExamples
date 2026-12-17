// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The Rosetta Code program calls a static method (Foo::new) and an instance method; the same two calls here.
struct MyClass;

impl MyClass {
    // instance method
    fn instance_method(&self, s: &str) {
        println!("{}", s);
    }

    // static method (an associated function without self)
    fn static_method(s: &str) {
        println!("{}", s);
    }
}

fn main() {
    let mc = MyClass;
    mc.instance_method("Hello instance world!");
    MyClass::static_method("Hello static world!");
}
