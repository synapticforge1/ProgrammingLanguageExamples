// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn demo[T](x0 T, y0 T, z0 T) {
	mut x := x0
	mut y := y0
	mut z := z0
	println('Before: x = ${x}; y = ${y}; z = ${z}')
	mut a := [x, y, z]
	a.sort()
	x = a[0]
	y = a[1]
	z = a[2]
	println('After:  x = ${x}; y = ${y}; z = ${z}')
}

fn main() {
	demo('lions, tigers, and', 'bears, oh my!', '(from the "Wizard of OZ")')
	demo(77444, -12, 0)
}
