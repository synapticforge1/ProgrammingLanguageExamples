// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data (the 3x3 matrix and the output format of main_py.py). See ATTRIBUTION.md.
fn print_matrix(label string, m [][]int) {
	println('${label}:')
	for row in m {
		println('  ${row}')
	}
	println('')
}

fn main() {
	mut transpose := [3][3]int{}
	matrix := [[1, 2, 3], [4, 5, 6], [7, 8, 9]]
	print_matrix('Original', matrix)
	for ial in 0 .. 3 {
		for jal in 0 .. 3 {
			transpose[ial][jal] = matrix[jal][ial]
		}
	}
	mut out := [][]int{}
	for ial in 0 .. 3 {
		out << transpose[ial][..]
	}
	print_matrix('Transposed', out)
}
