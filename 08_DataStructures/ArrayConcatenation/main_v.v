// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
module main

// starts here
pub fn main() {
	mut arr1 := [1, 2, 3, 4, 5]
	arr2 := [6, 6, 6, 6, 6]
	before := arr1.clone()

	arr1 << arr2
	println('${before} ~ ${arr2} => ${arr1}')
}
