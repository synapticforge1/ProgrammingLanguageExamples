// Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
pub fn main() {
	// Dynamic array definition
	mut array := []int{}
	// Append elements, using lessless
	array << 1
	array << 3
	array[0] = 2
	println(array[0])
}
