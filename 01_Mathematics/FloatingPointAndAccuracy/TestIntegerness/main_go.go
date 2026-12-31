// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"math"
	"strings"
)

// The fundamental piece of code needed for built-in floating point types
// is a test on the float64 type:

func Float64IsInt(f float64) bool {
	_, frac := math.Modf(f)
	return frac == 0
}

func Complex128IsInt(c complex128) bool {
	return imag(c) == 0 && Float64IsInt(real(c))
}

func py(b bool) string {
	if b {
		return "True"
	}
	return "False"
}

func main() {
	list := []complex128{1.0, 2, 3.0 + 0.0i, 4.1, 3 + 4i, 5.6 + 0i}
	parts := make([]string, len(list))
	for i, c := range list {
		parts[i] = py(Complex128IsInt(c))
	}
	fmt.Println("[" + strings.Join(parts, ", ") + "]")

	fmt.Println(py(Float64IsInt(25.000000)))
	fmt.Println(py(Float64IsInt(24.999999)))
	fmt.Println(py(Float64IsInt(25.000100)))
	fmt.Println(py(Float64IsInt(-2.1e120)))
	fmt.Println(py(Float64IsInt(-5e-2)))
	fmt.Println(py(Float64IsInt(math.NaN())))
	fmt.Println(py(Float64IsInt(math.Inf(1))))
	fmt.Println(py(Complex128IsInt(5.0 + 0.0i)))
	fmt.Println(py(Complex128IsInt(5 - 5i)))
}
