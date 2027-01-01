// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
// Note: `v` builds without optimization unless told to; build a speed test with `v -prod`.
import math
import time

// n rows of n + 1 numbers, one after another.
struct Equations {
	n     int
	width int
mut:
	numbers []f64
}

// Whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
fn new_equations(n int) Equations {
	mut numbers := []f64{cap: n * (n + 1)}
	mut seed := i64(1)
	for _ in 0 .. n {
		mut total := i64(0)
		for j in 0 .. n {
			seed = seed * 48271 % 2147483647
			number := seed % 2001 - 1000
			numbers << f64(number)
			total += number * i64(j % 10 + 1)
		}
		numbers << f64(total)
	}
	return Equations{n, n + 1, numbers}
}

// Moves the row with the largest number in column k up to row k, from column `from` on. This keeps rounding errors small.
fn (mut e Equations) pivot(k int, from int) {
	w := e.width
	mut best := k
	for i in k + 1 .. e.n {
		if math.abs(e.numbers[i * w + k]) > math.abs(e.numbers[best * w + k]) {
			best = i
		}
	}
	if best != k {
		for j in from .. w {
			e.numbers[k * w + j], e.numbers[best * w + j] = e.numbers[best * w + j], e.numbers[k * w + j]
		}
	}
}

// Finds the answers from the last one to the first.
fn (e &Equations) answers() []f64 {
	mut x := []f64{len: e.n}
	for i := e.n - 1; i >= 0; i-- {
		row := e.numbers[i * e.width..(i + 1) * e.width]
		mut rest := row[e.n]
		for j in i + 1 .. e.n {
			rest -= row[j] * x[j]
		}
		x[i] = rest / row[i]
	}
	return x
}

// row -= factor * top, for the columns from..to-1. Without bounds checks the C compiler can use vector instructions.
@[direct_array_access]
fn subtract(mut numbers []f64, row int, top int, factor f64, from int, to int) {
	for j in from .. to {
		numbers[row + j] -= factor * numbers[top + j]
	}
}

// Clears one column at a time.
fn row_by_row(mut e Equations) {
	w := e.width
	for k in 0 .. e.n {
		e.pivot(k, k)
		for i in k + 1 .. e.n {
			subtract(mut e.numbers, i * w, k * w, e.numbers[i * w + k] / e.numbers[k * w + k], k + 1, w)
		}
	}
}

// Subtracts eight rows from one, each times its factor. The eight rows lie one after another, w numbers apart. With plain
// pointers the C compiler sees that the numbers do not move, and can use vector instructions.
fn subtract_eight(mut numbers []f64, row int, first int, w int, from int) {
	unsafe {
		mut r := &f64(numbers.data) + row
		t := &f64(numbers.data) + first * w
		f0, f1, f2, f3 := r[first], r[first + 1], r[first + 2], r[first + 3]
		f4, f5, f6, f7 := r[first + 4], r[first + 5], r[first + 6], r[first + 7]
		for j in from .. w {
			r[j] = r[j] - f0 * t[j] - f1 * t[w + j] - f2 * t[2 * w + j] - f3 * t[3 * w + j] -
				f4 * t[4 * w + j] - f5 * t[5 * w + j] - f6 * t[6 * w + j] - f7 * t[7 * w + j]
		}
	}
}

// Clears eight columns at a time.
fn eight_columns(mut e Equations) {
	w := e.width
	for first := 0; first < e.n; first += 8 {
		last := math.min(first + 8, e.n)
		// Clear the eight columns by themselves, and keep each factor in the place that it cleared.
		for k in first .. last {
			e.pivot(k, first)
			for i in k + 1 .. e.n {
				factor := e.numbers[i * w + k] / e.numbers[k * w + k]
				e.numbers[i * w + k] = factor
				subtract(mut e.numbers, i * w, k * w, factor, k + 1, last)
			}
		}
		// Bring the rest of the eight rows up to date, then subtract all eight from each row below.
		for i in first + 1 .. last {
			for k in first .. i {
				subtract(mut e.numbers, i * w, k * w, e.numbers[i * w + k], last, w)
			}
		}
		for i in last .. e.n {
			subtract_eight(mut e.numbers, i * w, first, w, last)
		}
	}
}

fn report(name string, n int, eliminate fn (mut Equations)) {
	mut e := new_equations(n)
	watch := time.new_stopwatch()
	eliminate(mut e)
	x := e.answers()
	ms := f64(watch.elapsed().nanoseconds()) / 1e6
	mut total, mut worst := 0.0, 0.0
	for i, answer in x {
		total += answer
		worst = math.max(worst, math.abs(answer - f64(i % 10 + 1)))
	}
	verdict := if worst < 1e-9 { 'below' } else { 'NOT below' }
	println('${name}, ${n} equations: sum of the answers = ${total:.6f}, largest error ${verdict} 0.000000001')
	eprintln('${name}, ${n} equations: ${ms:.3f} ms')
}

fn main() {
	report('Row by row', 500, row_by_row)
	report('Fastest form', 500, eight_columns)
}
