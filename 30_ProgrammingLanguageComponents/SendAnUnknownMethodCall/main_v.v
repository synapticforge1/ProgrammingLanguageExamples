// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data (fixed method name, foo takes 5). See ATTRIBUTION.md.
// V has no run-time reflection for methods: the methods live in a map keyed by name.
struct Obj {
mut:
	methods map[string]fn (int) int
}

fn (mut o Obj) create_methods() Obj {
	o.methods['foo'] = fn (x int) int {
		return 42 + x
	}
	o.methods['bar'] = fn (x int) int {
		return 42 * x
	}
	return o
}

fn main() {
	mut obj := Obj{}
	obj = obj.create_methods()
	name := 'foo'
	if name in obj.methods {
		println(obj.methods[name](5))
	} else {
		println('No method of that name found!')
	}
}
