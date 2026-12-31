// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints the one table that main_py.py prints (step 10, one line per step); the steps 2 and 5 and the analytic solution are left out. f32 became f64: 20.017496 is only two f32 steps away from the rounding border 20.0175.
package main

import "core:fmt"

ivp_euler :: proc(y: f64, step: i32, end: i32) {

	y := y
	t := i32(0)

	for ; t <= end; t += step {
		fmt.printfln("%6.3f %6.3f", f64(t), y)
		y += f64(step) * cooling(f64(t), y)
	}
}

cooling :: proc(t: f64, temp: f64) -> f64 {
	return -0.07 * (temp - 20.0)
}

main :: proc() {
	ivp_euler(100.0, 10, 100)
}
