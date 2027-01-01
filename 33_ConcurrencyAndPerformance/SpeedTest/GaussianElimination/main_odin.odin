// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
package main

import "core:fmt"
import "core:simd"
import "core:time"

// n rows of n + 1 numbers, one after another.
Equations :: struct {
	n, width: int,
	numbers:  []f64,
}

// Whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
make_equations :: proc(n: int) -> Equations {
	e := Equations{n, n + 1, make([]f64, n * (n + 1))}
	seed := 1
	for i in 0 ..< n {
		total := 0
		for j in 0 ..< n {
			seed = seed * 48271 % 2147483647
			number := seed % 2001 - 1000
			row(e, i)[j] = f64(number)
			total += number * (j % 10 + 1)
		}
		row(e, i)[n] = f64(total)
	}
	return e
}

row :: #force_inline proc(e: Equations, i: int) -> []f64 {
	return e.numbers[i * e.width:][:e.width]
}

// Moves the row with the largest number in column k up to row k, from column `from` on. This keeps rounding errors small.
pivot :: proc(e: Equations, k, from: int) {
	best := k
	for i in k + 1 ..< e.n {
		if abs(row(e, i)[k]) > abs(row(e, best)[k]) {
			best = i
		}
	}
	if best != k {
		a, b := row(e, k), row(e, best)
		for j in from ..< e.width {
			a[j], b[j] = b[j], a[j]
		}
	}
}

// Finds the answers from the last one to the first.
answers :: proc(e: Equations, x: []f64) {
	#reverse for &answer, i in x {
		numbers := row(e, i)
		rest := numbers[e.n]
		for j in i + 1 ..< e.n {
			rest -= numbers[j] * x[j]
		}
		answer = rest / numbers[i]
	}
}

// row -= factor * top; both are equally long
subtract :: proc(#no_alias row, top: [^]f64, factor: f64, from, to: int) {
	for j in from ..< to {
		row[j] -= factor * top[j]
	}
}

// Clears one column at a time.
row_by_row :: proc(e: Equations) {
	for k in 0 ..< e.n {
		pivot(e, k, k)
		top := row(e, k)
		for i in k + 1 ..< e.n {
			numbers := row(e, i)
			subtract(raw_data(numbers), raw_data(top), numbers[k] / top[k], k + 1, e.width)
		}
	}
}

// Takes eight rows from one, each times its factor, from column `from` on. A vector holds eight numbers of a row.
subtract_eight :: proc(e: Equations, i, first, from: int) {
	Eight :: #simd[8]f64
	numbers := row(e, i)
	tops: [8][^]f64
	factors: [8]f64
	vectors: [8]Eight
	for m in 0 ..< 8 {
		tops[m] = raw_data(row(e, first + m))
		factors[m] = numbers[first + m]
		vectors[m] = factors[m]
	}
	j := from
	for ; j + 8 <= e.width; j += 8 {
		sum := simd.from_slice(Eight, numbers[j:])
		#unroll for m in 0 ..< 8 {
			sum -= vectors[m] * simd.from_slice(Eight, tops[m][j:][:8])
		}
		part := simd.to_array(sum)
		copy(numbers[j:], part[:])
	}
	for ; j < e.width; j += 1 {
		for m in 0 ..< 8 {
			numbers[j] -= factors[m] * tops[m][j]
		}
	}
}

// Clears eight columns at a time.
eight_columns :: proc(e: Equations) {
	for first := 0; first < e.n; first += 8 {
		last := min(first + 8, e.n)
		// Clear the eight columns by themselves, and keep each factor in the place that it cleared.
		for k in first ..< last {
			pivot(e, k, first)
			top := row(e, k)
			for i in k + 1 ..< e.n {
				numbers := row(e, i)
				numbers[k] /= top[k]
				subtract(raw_data(numbers), raw_data(top), numbers[k], k + 1, last)
			}
		}
		// Bring the rest of the eight rows up to date, then subtract all eight from each row below.
		for i in first + 1 ..< last {
			for k in first ..< i {
				subtract(raw_data(row(e, i)), raw_data(row(e, k)), row(e, i)[k], last, e.width)
			}
		}
		for i in last ..< e.n {
			subtract_eight(e, i, first, last)
		}
	}
}

report :: proc(name: string, n: int, eliminate: proc(e: Equations)) {
	e := make_equations(n)
	defer delete(e.numbers)
	x := make([]f64, n)
	defer delete(x)
	start := time.tick_now()
	eliminate(e)
	answers(e, x)
	ms := time.duration_milliseconds(time.tick_since(start))
	total, worst := 0.0, 0.0
	for answer, i in x {
		total += answer
		worst = max(worst, abs(answer - f64(i % 10 + 1)))
	}
	verdict := "below" if worst < 1e-9 else "NOT below"
	fmt.printfln("%s, %d equations: sum of the answers = %.6f, largest error %s 0.000000001", name, n, total, verdict)
	fmt.eprintfln("%s, %d equations: %.3f ms", name, n, ms)
}

main :: proc() {
	report("Row by row", 500, row_by_row)
	report("Fastest form", 500, eight_columns)
}
