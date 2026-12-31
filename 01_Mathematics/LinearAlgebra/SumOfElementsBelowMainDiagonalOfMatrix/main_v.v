// Rosetta Code: Sum of elements below main diagonal of matrix - https://rosettacode.org/wiki/Sum_of_elements_below_main_diagonal_of_matrix
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data (prints only the sum). See ATTRIBUTION.md.
fn main() {
	matrix := [
		[1, 3, 7, 8, 10],
		[2, 4, 16, 14, 4],
		[3, 1, 9, 18, 11],
		[12, 14, 17, 18, 20],
		[7, 1, 3, 9, 5],
	]
	mut sum := 0
	for i, row in matrix {
		for j, v in row {
			if i > j {
				sum += v
			}
		}
	}
	println(sum)
}
