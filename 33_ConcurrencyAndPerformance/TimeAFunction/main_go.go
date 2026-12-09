// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data (the functions of main_py.py; times go to stderr). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"math"
	"os"
	"strings"
	"time"
)

const reps = 10000

var sink int

func nothing() {}

func identity(x int) int { return x }

func qsort(l []int) []int {
	if len(l) <= 1 {
		return l
	}
	var lt, ge []int
	for _, y := range l[1:] {
		if y < l[0] {
			lt = append(lt, y)
		} else {
			ge = append(ge, y)
		}
	}
	out := append(qsort(lt), l[0])
	return append(out, qsort(ge)...)
}

func rangeN(n int) []int {
	v := make([]int, n)
	for i := range v {
		v[i] = i
	}
	return v
}

func show(v []int) string {
	s := make([]string, len(v))
	for i, x := range v {
		s[i] = fmt.Sprint(x)
	}
	return "[" + strings.Join(s, ", ") + "]"
}

// microseconds per call of f, measured with time.Now as in the Rosetta Code solution
func usec(f func()) float64 {
	t0 := time.Now()
	for i := 0; i < reps; i++ {
		f()
	}
	return float64(time.Since(t0).Nanoseconds()) / 1000 / reps
}

func report(label string, f func()) {
	fmt.Fprintf(os.Stderr, "%s takes %.4f microseconds per call\n", label, usec(f))
}

func main() {
	fmt.Println("nothing() -> none")
	report("nothing()", func() { nothing() })
	fmt.Println("identity(1) ->", identity(1))
	report("identity(1)", func() { sink += identity(1) })
	fmt.Println("pow(2, 30) ->", int(math.Pow(2, 30)))
	report("pow(2, 30)", func() { sink += int(math.Pow(2, 30)) })
	for n := 0; n < 10; n++ {
		fmt.Printf("qsort(range(%d)) -> %s\n", n, show(qsort(rangeN(n))))
		report(fmt.Sprintf("qsort(range(%d))", n), func() { sink += len(qsort(rangeN(n))) })
	}
}
