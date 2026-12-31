// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to print more types. See ATTRIBUTION.md.
fn main() {
	println(sizeof(i64))
	// Note (V 0.5.3 and later): int is 64 bits wide (it was 32), and a string, which holds two ints, takes 24 bytes (it was 16).
	println(sizeof(int))
	println(sizeof(u8))
	println(sizeof(f64))
	println(sizeof(string))
	println(sizeof(rune))
}
