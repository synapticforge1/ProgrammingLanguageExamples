// Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strconv"
	"strings"
)

func main() {
	n := []float64{-42, 0, -12, 1}
	d := []float64{-3, 1, 0, 0}
	fmt.Println("POLYNOMIAL LONG DIVISION")
	fmt.Printf("  %s / %s =\n", list(n, ""), list(d, ""))
	q, r, ok := pld(n, d)
	if ok {
		fmt.Printf(" %s remainder %s\n", list(q, ".0"), list(r[:degree(r)+1], ".0"))
	} else {
		fmt.Println("error")
	}
}

// list writes p as "[a, b, c]"; suffix follows a whole number ("" for the input, ".0" for the results).
func list(p []float64, suffix string) string {
	s := make([]string, len(p))
	for i, x := range p {
		s[i] = strconv.FormatFloat(x, 'f', -1, 64)
		if !strings.Contains(s[i], ".") {
			s[i] += suffix
		}
	}
	return "[" + strings.Join(s, ", ") + "]"
}

func degree(p []float64) int {
	for d := len(p) - 1; d >= 0; d-- {
		if p[d] != 0 {
			return d
		}
	}
	return -1
}

func pld(nn, dd []float64) (q, r []float64, ok bool) {
	if degree(dd) < 0 {
		return
	}
	nn = append(r, nn...)
	if degree(nn) >= degree(dd) {
		q = make([]float64, degree(nn)-degree(dd)+1)
		for degree(nn) >= degree(dd) {
			d := make([]float64, degree(nn)+1)
			copy(d[degree(nn)-degree(dd):], dd)
			q[degree(nn)-degree(dd)] = nn[degree(nn)] / d[degree(d)]
			for i := range d {
				d[i] *= q[degree(nn)-degree(dd)]
				nn[i] -= d[i]
			}
		}
	}
	return q, nn, true
}
