// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
)

// Go doesn't have generics, but sometimes a type definition helps
// readability and maintainability.   This example is written to
// the following function type, which uses float64.
type ffType func(float64) float64

// compose function requested by task
func compose(f, g ffType) ffType {
	return func(x float64) float64 {
		return f(g(x))
	}
}

func main() {
	fs := []ffType{
		compose(math.Sin, math.Asin),
		compose(math.Cos, math.Acos),
		compose(func(x float64) float64 { return math.Pow(x, 3) }, func(x float64) float64 { return math.Pow(x, 1.0/3.0) }),
	}
	r := make([]string, len(fs))
	for i, f := range fs {
		r[i] = strconv.FormatFloat(f(.5), 'g', 14, 64) // 14 significant digits (D74)
	}
	fmt.Println("[" + strings.Join(r, ", ") + "]")
}
