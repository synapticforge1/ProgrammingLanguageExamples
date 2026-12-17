// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
struct MyClass {}

// Methods in V are functions with a receiver argument between fn and the name
fn (mc MyClass) instance_method(s string) {
	println(s)
}

// V has no static methods on a struct instance; a plain function (or Type.name) plays that part
fn MyClass.static_method(s string) {
	println(s)
}

fn main() {
	mc := MyClass{}
	mc.instance_method('Hello instance world!')
	MyClass.static_method('Hello static world!')
}
