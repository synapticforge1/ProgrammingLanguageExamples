// Rosetta Code: Loop over multiple arrays simultaneously - https://rosettacode.org/wiki/Loop_over_multiple_arrays_simultaneously
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main() {
	arrays := [['a','b','c'],['A','B','C'],['1','2','3']]
	for i in 0..arrays[0].len {
		println('${arrays[0][i]}${arrays[1][i]}${arrays[2][i]}')
	}
}
