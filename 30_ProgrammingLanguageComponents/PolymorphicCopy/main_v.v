// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC interface, embedded structs and methods are kept; T, S1 and S2 of the shared program replace
// Tina, Sara and Ryan (V reserves single-letter capital names, so they are Base, Sub1 and Sub2 here; the printed names
// are T, S1 and S2), and a clone method copies each struct behind the interface.
interface Speaker {
mut:
	speak()
	clone() &Speaker
	set_value(v string)
}

struct Base {
mut:
	my_value string = "I'm a T."
}

// embedding: S1 and S2 hold a T
struct Sub1 {
mut:
	t Base
}

struct Sub2 {
mut:
	t Base
}

fn (mut x Base) set_value(v string) {
	x.my_value = v
}

fn (mut x Sub1) set_value(v string) {
	x.t.my_value = v
}

fn (mut x Sub2) set_value(v string) {
	x.t.my_value = v
}

fn (x &Base) speak() {
	println('T Hello ${x.my_value}')
}

fn (x &Sub1) speak() {
	println('S1 Meow ${x.t.my_value}')
}

fn (x &Sub2) speak() {
	println('S2 Woof ${x.t.my_value}')
}

fn (x &Base) clone() &Speaker {
	return &Base{
		my_value: x.my_value
	}
}

fn (x &Sub1) clone() &Speaker {
	return &Sub1{
		t: x.t
	}
}

fn (x &Sub2) clone() &Speaker {
	return &Sub2{
		t: x.t
	}
}

fn main() {
	println('creating initial objects of types S1, S2, and T')
	mut a := &Speaker(&Sub1{})
	a.set_value('Green')
	a.speak()

	mut b := &Speaker(&Sub2{})
	b.set_value('Blue')
	b.speak()

	mut u := &Speaker(&Base{})
	u.set_value('Purple')
	u.speak()

	println('Making copy of a as u, colors and types should match')
	u = a.clone()
	u.speak()
	a.speak()
	println("Assigning new color to u, A's color should be unchanged.")
	u.set_value('Orange')
	u.speak()
	a.speak()

	println('Assigning u to reference same object as b, colors and types should match')
	u = b
	u.speak()
	b.speak()
	println("Assigning new color to u. Since u,b references same object b's color changes as well")
	u.set_value('Yellow')
	u.speak()
	b.speak()
}
