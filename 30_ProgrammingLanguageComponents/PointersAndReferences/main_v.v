// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data (it printed an address; this prints values). See ATTRIBUTION.md.
struct Cell {
mut:
	value int
}

fn foo(s string) {
	println(s)
}

fn main() {
	d := &Cell{
		value: 10
	}
	println(d.value)

	b := [foo] // a function in an array
	b[0]('foo')

	mut x := 3
	p := &x
	println('var = ${x}, *pointer = ${unsafe { *p }}')
	unsafe {
		*p = 42
	}
	println('after *pointer = 42: var = ${x}')
	mut y := 7
	mut q := &y
	println('pointer rebound to other: *pointer = ${unsafe { *q }}')

	data := [1, 2, 3, 7]
	pa := &data[0]
	println('element 4 through an array pointer: ${unsafe { pa[3] }}')

	mut c := Cell{
		value: 0
	}
	alias := &c
	c.value = 5
	println('alias of an object sees the change: ${alias.value}')

	mut arr := [1, 2, 3]
	same := arr
	arr[0] = 99
	copied := arr.clone()
	arr[1] = 77
	println('arr = ${arr[0]} ${arr[1]} ${arr[2]}, alias = ${same[0]} ${same[1]} ${same[2]}, copy = ${copied[0]} ${copied[1]} ${copied[2]}')

	q = unsafe { nil }
	println('pointer is null: ${q == unsafe { nil }}')
}
