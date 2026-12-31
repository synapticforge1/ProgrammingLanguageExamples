// Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The output is the magnitude of each value, like main_py.py.
package main

import (
	"fmt"
	"math"
	"math/cmplx"
)

func ditfft2(x []float64, y []complex128, n, s int) {
	if n == 1 {
		y[0] = complex(x[0], 0)
		return
	}
	ditfft2(x, y, n/2, 2*s)
	ditfft2(x[s:], y[n/2:], n/2, 2*s)
	for k := 0; k < n/2; k++ {
		tf := cmplx.Rect(1, -2*math.Pi*float64(k)/float64(n)) * y[k+n/2]
		y[k], y[k+n/2] = y[k]+tf, y[k]-tf
	}
}

func main() {
	x := []float64{1, 1, 1, 1, 0, 0, 0, 0}
	y := make([]complex128, len(x))
	ditfft2(x, y, len(x), 1)
	for i, c := range y {
		if i > 0 {
			fmt.Print(" ")
		}
		fmt.Printf("%.3f", cmplx.Abs(c))
	}
	fmt.Println()
}
