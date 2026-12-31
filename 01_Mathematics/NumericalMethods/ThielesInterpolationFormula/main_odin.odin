// Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The 10 printed decimals are the stable ones: reciprocal differences magnify rounding, so later ones depend on the math library (D74).
// Odin has no closures, so the inverse is a struct that keeps the table and the top row of rho.
package main

import "core:fmt"
import "core:math"

N :: 32

Thiele :: struct {
	x, y, rho0: [N]f64,
}

thiele_interpolator :: proc(x, y: [N]f64) -> Thiele {
	x, y := x, y
	rho: [N][N]f64
	for i in 0 ..< N {
		rho[i][0] = y[i]
	}
	for i in 0 ..< N - 1 {
		rho[i][1] = (x[i] - x[i + 1]) / (rho[i][0] - rho[i + 1][0])
	}
	for i in 2 ..< N {
		for j in 0 ..< N - i {
			rho[j][i] = (x[j] - x[j + i]) / (rho[j][i - 1] - rho[j + 1][i - 1]) + rho[j + 1][i - 2]
		}
	}
	return Thiele{x, y, rho[0]}
}

interpolate :: proc(t: ^Thiele, xin: f64) -> f64 {
	a := 0.0
	for i := N - 1; i > 1; i -= 1 {
		a = (xin - t.x[i - 1]) / (t.rho0[i] - t.rho0[i - 2] + a)
	}
	return t.y[0] + (xin - t.x[0]) / (t.rho0[1] + a)
}

main :: proc() {
	// task 1: build 32 row trig table
	x_val, t_sin, t_cos, t_tan: [N]f64
	for i in 0 ..< N {
		x_val[i] = f64(i) * 0.05
		t_sin[i] = math.sin(x_val[i])
		t_cos[i] = math.cos(x_val[i])
		t_tan[i] = math.tan(x_val[i])
	}

	// task 2: define inverses
	i_sin := thiele_interpolator(t_sin, x_val)
	i_cos := thiele_interpolator(t_cos, x_val)
	i_tan := thiele_interpolator(t_tan, x_val)

	// task 3: demonstrate identities
	fmt.printfln("%.10f", 6 * interpolate(&i_sin, 0.5))
	fmt.printfln("%.10f", 3 * interpolate(&i_cos, 0.5))
	fmt.printfln("%.10f", 4 * interpolate(&i_tan, 1.0))
}
