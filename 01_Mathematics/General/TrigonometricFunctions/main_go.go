// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Each value is printed with strconv 'g' and 14 digits (D74): 14 significant digits.
package main

import (
	"fmt"
	"math"
	"strconv"
)

const d = 45.
const r = math.Pi / 4

func g14(x float64) string {
	return strconv.FormatFloat(x, 'g', 14, 64)
}

func main() {
	fmt.Printf("Sine: %s %s\n", g14(math.Sin(r)), g14(math.Sin(d*math.Pi/180)))
	fmt.Printf("Cosine: %s %s\n", g14(math.Cos(r)), g14(math.Cos(d*math.Pi/180)))
	fmt.Printf("Tangent: %s %s\n", g14(math.Tan(r)), g14(math.Tan(d*math.Pi/180)))
	asin := math.Asin(math.Sin(r))
	fmt.Printf("Arcsine: %s %s\n", g14(asin), g14(asin*180/math.Pi))
	acos := math.Acos(math.Cos(r))
	fmt.Printf("Arccosine: %s %s\n", g14(acos), g14(acos*180/math.Pi))
	atan := math.Atan(math.Tan(r))
	fmt.Printf("Arctangent: %s %s\n", g14(atan), g14(atan*180/math.Pi))
}
