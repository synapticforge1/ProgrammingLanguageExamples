// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3: x = ~x + 1), adapted to the shared test data (u32 patterns for seven values). See ATTRIBUTION.md.
fn main() {
	for n in [0, 1, -1, 42, -42, 2147483647, -2147483647 - 1] {
		b := u32(n)
		mut x := b
		x = ~x + 1
		// Note (V 0.5.3 and later): int is 64 bits wide, so i32(x) reads the 32-bit pattern as a signed number.
		println('n=${n} bits=${bin32(b)} flipped=${bin32(~b)} plus_one=${bin32(x)} result=${i32(x)}')
	}
}

fn bin32(x u32) string {
	mut s := ''
	for i := 31; i >= 0; i-- {
		s += if (x >> u32(i)) & 1 == 1 { '1' } else { '0' }
	}
	return s
}
