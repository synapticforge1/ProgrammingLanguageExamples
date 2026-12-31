// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py's table: normalization keeps the sign by subtracting a full turn instead of math.Mod, each value rounded to 4 decimals). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
)

func norm(a, n float64) float64 {
	for a <= -n {
		a += n
	}
	for a >= n {
		a -= n
	}
	return a
}

func d2d(d float64) float64 { return norm(d, 360) }

func g2g(g float64) float64 { return norm(g, 400) }

func m2m(m float64) float64 { return norm(m, 6400) }

func r2r(r float64) float64 { return norm(r, 2*math.Pi) }

func d2g(d float64) float64 { return d2d(d) * 400 / 360 }

func d2m(d float64) float64 { return d2d(d) * 6400 / 360 }

func d2r(d float64) float64 { return d2d(d) * math.Pi / 180 }

func g2d(g float64) float64 { return g2g(g) * 360 / 400 }

func g2m(g float64) float64 { return g2g(g) * 6400 / 400 }

func g2r(g float64) float64 { return g2g(g) * math.Pi / 200 }

func m2d(m float64) float64 { return m2m(m) * 360 / 6400 }

func m2g(m float64) float64 { return m2m(m) * 400 / 6400 }

func m2r(m float64) float64 { return m2m(m) * math.Pi / 3200 }

func r2d(r float64) float64 { return r2r(r) * 180 / math.Pi }

func r2g(r float64) float64 { return r2r(r) * 200 / math.Pi }

func r2m(r float64) float64 { return r2r(r) * 3200 / math.Pi }

func same(a float64) float64 { return a }

// Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
// double, its exact error e comes from Dekker's two-product (no fma needed).
func fmtAngle(x float64) string {
	a := math.Abs(x)
	p := a * 10000.0
	c := 134217729.0 * a
	ah := c - (c - a)
	al := a - ah
	e := (ah*10000.0 - p) + al*10000.0
	r := math.Floor(p)
	t := (p - r) - 0.5
	n := int64(r)
	if t > 0 || (t == 0 && e > 0) {
		n++
	} else if t == 0 && e == 0 && n%2 == 1 {
		n++
	}
	frac := strings.TrimRight(fmt.Sprintf("%04d", n%10000), "0")
	if frac == "" {
		frac = "0"
	}
	sign := ""
	if x < 0 {
		sign = "-"
	}
	return sign + strconv.FormatInt(n/10000, 10) + "." + frac
}

func pad(s string) string { return fmt.Sprintf("%-16s", s) }

func main() {
	angles := []float64{-2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 399, 6399, 1000000}
	names := []string{"Degrees", "Gradians", "Mils", "Radians"}
	normal := []func(float64) float64{d2d, g2g, m2m, r2r}
	convert := [][]func(float64) float64{
		{same, d2g, d2m, d2r},
		{g2d, same, g2m, g2r},
		{m2d, m2g, same, m2r},
		{r2d, r2g, r2m, same},
	}
	fmt.Println(pad("Angle") + pad("Normalized") + pad("Unit") + pad("Degrees") + pad("Gradians") + pad("Mils") + "Radians")
	for _, angle := range angles {
		for i := 0; i < 4; i++ {
			n := normal[i](angle)
			line := pad(fmtAngle(angle)) + pad(fmtAngle(n)) + pad(names[i])
			for j := 0; j < 4; j++ {
				if j < 3 {
					line += pad(fmtAngle(convert[i][j](n)))
				} else {
					line += fmtAngle(convert[i][j](n))
				}
			}
			fmt.Println(line)
		}
	}
}
