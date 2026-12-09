// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main() {
	mut nums := [2, 4, 3, 1, 2]
	println(nums.map(it.str()).join(' '))
	nums.sort()
	println(nums.map(it.str()).join(' '))
}
