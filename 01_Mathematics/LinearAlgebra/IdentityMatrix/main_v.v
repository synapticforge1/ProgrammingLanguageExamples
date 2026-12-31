// Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
// Transliterated from main_go.go (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn identity(n int) [][]int {
	mut m := [][]int{len: n, init: []int{len: n}}
	for i in 0 .. n {
		m[i][i] = 1
	}
	return m
}

fn main() {
	print('\nIdentity_Matrix_n5: \n\n')
	for row in identity(5) {
		println('[' + row.map(it.str()).join(', ') + ']')
	}
}
