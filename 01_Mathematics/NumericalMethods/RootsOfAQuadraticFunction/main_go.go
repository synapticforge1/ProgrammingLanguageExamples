// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Numbers print rounded to 14 significant digits (D74), because the last digits depend on the form of the formula.
package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
)

func qr(a, b, c float64) ([]float64, []complex128) {
	d := b*b - 4*a*c
	switch {
	case d == 0:
		// single root
		return []float64{-b / (2 * a)}, nil
	case d > 0:
		// two real roots
		if b < 0 {
			d = math.Sqrt(d) - b
		} else {
			d = -math.Sqrt(d) - b
		}
		return []float64{d / (2 * a), (2 * c) / d}, nil
	case d < 0:
		// two complex roots

		den := 1 / (2 * a)
		t1 := complex(-b*den, 0)
		t2 := complex(0, math.Sqrt(-d)*den)
		return nil, []complex128{t1 + t2, t1 - t2}
	}
	// otherwise d overflowed or a coefficient was NAN
	return []float64{d}, nil
}

// 14 significant digits (an exact tie goes to the even digit), shortest form, written like Python's repr
func num(x float64) string {
	v, _ := strconv.ParseFloat(strconv.FormatFloat(x, 'e', 13, 64), 64)
	if v != 0 && math.Abs(v) < 1e-4 {
		return strconv.FormatFloat(v, 'e', -1, 64)
	}
	s := strconv.FormatFloat(v, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

func cnum(z complex128) string {
	if real(z) == 0 {
		return num(imag(z)) + "i"
	}
	return num(real(z)) + " + " + num(imag(z)) + "i"
}

func test(a, b, c float64) {
	fmt.Printf("Equation(%s, %s, %s)\n", num(a), num(b), num(c))
	r, i := qr(a, b, c)
	switch len(r) {
	case 1:
		fmt.Printf("X1,2 = %s\n", num(r[0]))
	case 2:
		fmt.Printf("X1 = %s, X2 = %s\n", num(r[0]), num(r[1]))
	default:
		fmt.Printf("X1 = %s, X2 = %s\n", cnum(i[0]), cnum(i[1]))
	}
}

func main() {
	for _, c := range [][3]float64{
		{1, 22, -1323}, // two distinct real roots
		{6, -23, 20},   //   with a != 1
		{1, -1e9, 1},   //   with one root near zero
		{1, 2, 1},      // one real root (double root)
		{1, 0, 1},      // two imaginary roots
		{1, 1, 1},      // two complex roots
	} {
		test(c[0], c[1], c[2])
	}
}
