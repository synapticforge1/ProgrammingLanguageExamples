// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (the Rosetta Code V solution shows the 4-D array task, which the shared output does not cover). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A 2-D array kept in one flat array; fortran selects column-major (order='F') storage.
struct Matrix {
	data    []int
	rows    int
	cols    int
	fortran bool
}

fn (m Matrix) get(i int, j int) int {
	if m.fortran {
		return m.data[j * m.rows + i]
	}
	return m.data[i * m.cols + j]
}

fn format_vec(v []int) string {
	return '[' + v.map(it.str()).join(' ') + ']'
}

fn print_matrix(name string, m Matrix) {
	println('${name}:')
	for i in 0 .. m.rows {
		mut row := []int{}
		for j in 0 .. m.cols {
			row << m.get(i, j)
		}
		open := if i == 0 { '[' } else { ' ' }
		close := if i == m.rows - 1 { ']' } else { '' }
		println(open + format_vec(row) + close)
	}
	println('')
}

// a.reshape(-1): row by row (C order)
fn reshape(m Matrix) []int {
	mut out := []int{}
	for i in 0 .. m.rows {
		for j in 0 .. m.cols {
			out << m.get(i, j)
		}
	}
	return out
}

// a.reshape(-1, order='F'): column by column
fn reshape_order_f(m Matrix) []int {
	mut out := []int{}
	for j in 0 .. m.cols {
		for i in 0 .. m.rows {
			out << m.get(i, j)
		}
	}
	return out
}

fn main() {
	a := Matrix{[1, 2, 3, 4], 2, 2, false} // stored 1 2 3 4, row-major
	b := Matrix{[1, 3, 2, 4], 2, 2, true} // same values, stored column-major

	print_matrix('a', a)
	print_matrix('b', b)
	println('reshaped a:\n${format_vec(reshape(a))}\n')
	println('reshaped b:\n${format_vec(reshape(b))}\n')
	println('reshaped b order a:\n${format_vec(reshape_order_f(b))}')
}
