// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main() {
	// allocate 10 ints (40 bytes) on the heap, uninitialized
	mut p := unsafe { &int(malloc(10 * int(sizeof(int)))) }
	mut sum := 0
	unsafe {
		for i in 0 .. 10 {
			p[i] = i * i
			sum += p[i]
		}
	}
	println('heap: 10 ints filled with i*i, sum = ${sum}')

	p = unsafe { &int(realloc_data(&u8(p), 10 * int(sizeof(int)), 11 * int(sizeof(int)))) }
	sum = 0
	unsafe {
		p[10] = 100
		for i in 0 .. 11 {
			sum += p[i]
		}
	}
	println('heap: grown to 11 ints, last = ${unsafe { p[10] }}, sum = ${sum}')

	z := unsafe { &int(vcalloc(10 * int(sizeof(int)))) }
	sum = 0
	unsafe {
		for i in 0 .. 10 {
			sum += z[i]
		}
	}
	println('heap: zeroed 10 ints, sum = ${sum}')

	mut onstack := [10]int{} // fixed-size array: lives on the stack
	sum = 0
	for i in 0 .. 10 {
		onstack[i] = i * 3
		sum += onstack[i]
	}
	println('stack: 10 ints filled with i*3, sum = ${sum}')

	unsafe {
		free(p)
		free(z)
	}
	println('released')
}
