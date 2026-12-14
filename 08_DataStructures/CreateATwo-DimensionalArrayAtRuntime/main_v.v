// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main() {
	// dimensions (read with os.input on the RC page)
	row := 4
	col := 5

	// create 2d array of specified size
	mut arr2d := [][]int{len: row, init: []int{len: col}}

	// assign values
	for i in 0 .. row {
		for j in 0 .. col {
			arr2d[i][j] = 1 + i + j
		}
	}

	// view
	for r in arr2d {
		println('[ ${r.map(it.str()).join(', ')} ]')
	}

	// clear
	arr2d.clear()
}
