// Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output format (the input matrix of main_py.py only, one "[a, b, c, d]" line per row with %.1f like main_py.py; all matrix literals are f64 for the current V; the RC rows are divided and reduced as before). See ATTRIBUTION.md.
fn rref(input [][]f64) [][]f64 {
	mut m := [][]f64{cap: input.len}
	for row in input {
		m << row.clone()
	}
	rows, cols := m.len, m[0].len
	mut lead := 0
	for r in 0 .. rows {
		if lead >= cols {
			break
		}
		mut i := r
		for m[i][lead] == 0 {
			i++
			if i == rows {
				i = r
				lead++
				if lead == cols {
					return m
				}
			}
		}
		m[i], m[r] = m[r], m[i]
		div := m[r][lead]
		for j in 0 .. cols {
			m[r][j] /= div
		}
		for k in 0 .. rows {
			if k != r && m[k][lead] != 0 {
				f := m[k][lead]
				for j in 0 .. cols {
					m[k][j] -= f * m[r][j]
				}
			}
		}
		lead++
	}
	return m
}

fn fmt(v f64) string {
	return '${v:.1f}'
}

fn show(m [][]f64) {
	for row in m {
		println('[' + row.map(fmt(it)).join(', ') + ']')
	}
}

fn main() {
	a := [[1.0, 2.0, -1.0, -4.0], [2.0, 3.0, -1.0, -11.0], [-2.0, 0.0, -3.0, 22.0]]
	ra := rref(a)
	show(ra)
}
