// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints the lines of main_py.py; the "relative error" is the absolute one: y minus the exact solution. f32 became f64, because the rounding of f32 is larger than the error of the method; t = 0 and t = 10 are printed too.
package runge_kutta

import "core:fmt"
import "core:math"

func :: proc(x: f64, y: f64) -> f64 {
    return x * math.sqrt(y)
}

main :: proc() {
    STEPS :: 100
    sols: [STEPS + 1]f64

    x0, y0, h := f64(0.0), f64(1.0), f64(0.1)
    xn, yn    := x0, y0

    sols[0] = y0
    factor := f64(1.0 / 6.0)

    for &sol in sols[1:] {
        dy1 := h * func(xn,yn)
        dy2 := h * func(xn + 0.5 * h, yn + 0.5 * dy1)
        dy3 := h * func(xn + 0.5 * h, yn + 0.5 * dy2)
        dy4 := h * func(xn +       h, yn +       dy3)
        sol = yn + factor * (dy1 + 2 * dy2 + 2 * dy3 + dy4)
        yn  = sol
        xn  = xn + h
    }

    for i in 0..=STEPS {
        if i % 10 == 0 {
            exact := (1.0 / 16.0) * math.pow((math.pow(f64(i / 10), 2) + 4), 2)
            error := sols[i] - exact
            fmt.printfln("y(%4.1f) =%10.5f (relative error:%+12.4e)", f64(i / 10), sols[i], error)
        }
    }
}
