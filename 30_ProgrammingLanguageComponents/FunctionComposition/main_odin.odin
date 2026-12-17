// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:strconv"

Compositor :: struct($ARG, $INTER, $RET: typeid) {
	func1: #type proc "contextless" (_: ARG) -> INTER,
	func2: #type proc "contextless" (_: INTER) -> RET,
}

compose :: proc(
	f: #type proc "contextless" (_: $INTER) -> $RET,
	g: #type proc "contextless" (_: $ARG) -> INTER,
) -> Compositor(ARG, RET, INTER) {
	return {g, f}
}

// RC applied func1 after func2, which composes g(f(x)); the task wants f(g(x)).
call :: proc(c: Compositor($ARG, $INTER, $RET), arg: ARG) -> RET {
	return c.func2(c.func1(arg))
}

cube :: proc "contextless" (x: f64) -> f64 {return math.pow_f64(x, 3.0)}
cuberoot :: proc "contextless" (x: f64) -> f64 {return math.pow_f64(x, 1.0 / 3.0)}

// each value rounded to 14 significant digits (D74): scientific text with 13 digits after the point, read back
r14 :: proc(x: f64) -> f64 {
	v, _ := strconv.parse_f64(fmt.tprintf("%.13e", x))
	return v
}

main :: proc() {
	comp := compose(math.sin_f64, math.asin_f64) // have to use specific functions. Odin's polymorphism doesn't play nice with procedure groups
	comp2 := compose(math.cos_f64, math.acos_f64)
	comp3 := compose(cube, cuberoot)
	fmt.printfln("[%v, %v, %v]", r14(call(comp, 0.5)), r14(call(comp2, 0.5)), r14(call(comp3, 0.5)))
}
