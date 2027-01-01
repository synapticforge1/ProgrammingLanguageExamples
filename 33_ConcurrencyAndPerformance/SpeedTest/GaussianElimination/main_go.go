// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
package main

import (
	"fmt"
	"math"
	"os"
	"time"
)

// n rows of n + 1 numbers, one after another.
type equations struct {
	n, width int
	numbers  []float64
}

// Whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
func newEquations(n int) equations {
	numbers := make([]float64, 0, n*(n+1))
	seed := int64(1)
	for range n {
		total := int64(0)
		for j := range n {
			seed = seed * 48271 % 2147483647
			number := seed%2001 - 1000
			numbers = append(numbers, float64(number))
			total += number * int64(j%10+1)
		}
		numbers = append(numbers, float64(total))
	}
	return equations{n, n + 1, numbers}
}

func (e equations) row(i int) []float64 {
	return e.numbers[i*e.width : (i+1)*e.width]
}

// Moves the row with the largest number in column k up to row k, from column `from` on. This keeps rounding errors small.
func (e equations) pivot(k, from int) {
	best := k
	for i := k + 1; i < e.n; i++ {
		if math.Abs(e.row(i)[k]) > math.Abs(e.row(best)[k]) {
			best = i
		}
	}
	if best != k {
		a, b := e.row(k), e.row(best)
		for j := from; j < e.width; j++ {
			a[j], b[j] = b[j], a[j]
		}
	}
}

// Finds the answers from the last one to the first.
func (e equations) answers() []float64 {
	x := make([]float64, e.n)
	for i := e.n - 1; i >= 0; i-- {
		row := e.row(i)
		rest := row[e.n]
		for j := i + 1; j < e.n; j++ {
			rest -= row[j] * x[j]
		}
		x[i] = rest / row[i]
	}
	return x
}

// row -= factor * top
func subtract(row, top []float64, factor float64) {
	top = top[:len(row)]
	for j := range row {
		row[j] -= factor * top[j]
	}
}

// Clears one column at a time.
func rowByRow(e equations) {
	for k := range e.n {
		e.pivot(k, k)
		top := e.row(k)
		for i := k + 1; i < e.n; i++ {
			row := e.row(i)
			subtract(row[k+1:], top[k+1:], row[k]/top[k])
		}
	}
}

// Subtracts eight rows from one, each times its factor, from column `from` on. The slices are cut to the same length, so that
// Go checks the bounds only once.
func (e equations) subtractEight(row []float64, first, from int) {
	rest := row[from:]
	t0, t1 := e.row(first)[from:][:len(rest)], e.row(first + 1)[from:][:len(rest)]
	t2, t3 := e.row(first + 2)[from:][:len(rest)], e.row(first + 3)[from:][:len(rest)]
	t4, t5 := e.row(first + 4)[from:][:len(rest)], e.row(first + 5)[from:][:len(rest)]
	t6, t7 := e.row(first + 6)[from:][:len(rest)], e.row(first + 7)[from:][:len(rest)]
	f := [8]float64(row[first:])
	f0, f1, f2, f3, f4, f5, f6, f7 := f[0], f[1], f[2], f[3], f[4], f[5], f[6], f[7]
	for j := range rest {
		rest[j] = rest[j] - f0*t0[j] - f1*t1[j] - f2*t2[j] - f3*t3[j] - f4*t4[j] - f5*t5[j] - f6*t6[j] - f7*t7[j]
	}
}

// Clears eight columns at a time.
func eightColumns(e equations) {
	for first := 0; first < e.n; first += 8 {
		last := min(first+8, e.n)
		// Clear the eight columns by themselves, and keep each factor in the place that it cleared.
		for k := first; k < last; k++ {
			e.pivot(k, first)
			top := e.row(k)
			for i := k + 1; i < e.n; i++ {
				row := e.row(i)
				row[k] /= top[k]
				subtract(row[k+1:last], top[k+1:last], row[k])
			}
		}
		// Bring the rest of the eight rows up to date, then subtract all eight from each row below.
		for i := first + 1; i < last; i++ {
			for k := first; k < i; k++ {
				subtract(e.row(i)[last:], e.row(k)[last:], e.row(i)[k])
			}
		}
		for i := last; i < e.n; i++ {
			e.subtractEight(e.row(i), first, last)
		}
	}
}

func report(name string, n int, eliminate func(equations)) {
	e := newEquations(n)
	start := time.Now()
	eliminate(e)
	x := e.answers()
	ms := time.Since(start).Seconds() * 1000
	total, worst := 0.0, 0.0
	for i, answer := range x {
		total += answer
		worst = max(worst, math.Abs(answer-float64(i%10+1)))
	}
	verdict := "below"
	if worst >= 1e-9 {
		verdict = "NOT below"
	}
	fmt.Printf("%s, %d equations: sum of the answers = %.6f, largest error %s 0.000000001\n", name, n, total, verdict)
	fmt.Fprintf(os.Stderr, "%s, %d equations: %.3f ms\n", name, n, ms)
}

func main() {
	report("Row by row", 500, rowByRow)
	report("Fastest form", 500, eightColumns)
}
