// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Transliterated from main_rs.rs (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
@[packed]
struct Packed {
	c u8
	i u32
}

struct Padded {
	c u8
	i u32
}

@[noinline]
fn add(a int, b int) int {
	return a + b
}

@[inline]
fn sub(a int, b int) int {
	return a - b
}

@[deprecated: 'use add']
fn old_add(a int, b int) int {
	return a + b
}

fn main() {
	println('@[packed] sizeof = ${sizeof(Packed)}')
	println('plain struct sizeof = ${sizeof(Padded)}')
	println('@[noinline] add(2, 3) = ${add(2, 3)}')
	println('@[inline] sub(5, 3) = ${sub(5, 3)}')
	println('@[deprecated] old_add(2, 3) = ${old_add(2, 3)}')
	$if x64 {
		println('$if x64: compile-time condition is true')
	} $else {
		println('$if x64: compile-time condition is false')
	}
}
