// Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data (adds the parenthesization listing of main_py.py). See ATTRIBUTION.md.
const int_max = max_int // builtin const

struct MatrixChain {
	mut:
	may [][]int
	say [][]int
	dim []int
	nir int
}

fn (mut mc MatrixChain) mat_chain_order() {
	mc.may = [][]int{len: mc.nir, init: []int{len: mc.nir, init: 0}}
	mc.say = [][]int{len: mc.nir, init: []int{len: mc.nir, init: 0}}
	for ial in 0 .. mc.nir {
		mc.may[ial][ial] = 0
	}
	for length in 2 .. mc.nir + 1 {
		for ial in 0 .. mc.nir - length + 1 {
			jir := ial + length - 1
			mc.may[ial][jir] = int_max
			for kal in ial .. jir {
				// Note (V 0.5.3): a next line that starts with + at the same indentation is dropped, so the + ends this one.
				cost := mc.may[ial][kal] + mc.may[kal + 1][jir] +
					mc.dim[ial] * mc.dim[kal + 1] * mc.dim[jir + 1]
				if cost < mc.may[ial][jir] {
					mc.may[ial][jir] = cost
					mc.say[ial][jir] = kal
				}
			}
		}
	}
}

fn (mut mc MatrixChain) path(air int, bir int) string {
	if air == bir { return (rune(65 + air)).str() }
	return "(" + mc.path(air, mc.say[air][bir]) + mc.path(mc.say[air][bir] + 1, bir) + ")"
}

fn (mut mc MatrixChain) pr_chain_order() {
	println("Order : " + mc.path(0, mc.nir - 1))
}

// All ways to put the parentheses on n matrices numbered from k (main_py.py's parens).
fn aux(n int, k int) []string {
	mut r := []string{}
	if n == 1 {
		r << k.str()
	} else if n == 2 {
		r << '[${k}, ${k + 1}]'
	} else {
		for i in 1 .. n {
			for u in aux(i, k) {
				for v in aux(n - i, k + i) {
					r << '[${u}, ${v}]'
				}
			}
		}
	}
	return r
}

fn main() {
	for u in aux(4, 0) {
		println(u)
	}
	println('')
	dims_2d := [
		[5, 6, 3, 1],
		[1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2],
		[1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10],
	]
	mut mc := &MatrixChain{}
	for dims in dims_2d {
		mc.dim = dims
		mc.nir = dims.len - 1
		println('Dims  : ${dims}')
		mc.mat_chain_order()
		mc.pr_chain_order()
		println('Cost  : ${mc.may[0][mc.nir - 1]}')
		println("")
	}
}
