// Rosetta Code: Numeric error propagation - https://rosettacode.org/wiki/Numeric_error_propagation
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"

// An uncertain number: a value with a one-sigma error (delta). The "_c" procedures take a plain number.
I :: struct {
	value: f64,
	delta: f64,
}

make_i :: proc(value, delta: f64) -> I {
	return I{value, abs(delta)}
}

reciprocal :: proc(a: I) -> I {return make_i(1.0 / a.value, a.delta / (a.value * a.value))}
neg :: proc(a: I) -> I {return make_i(-a.value, a.delta)}
add :: proc(a, b: I) -> I {return make_i(a.value + b.value, math.sqrt(a.delta * a.delta + b.delta * b.delta))}
add_c :: proc(a: I, c: f64) -> I {return make_i(a.value + c, a.delta)}
sub :: proc(a, b: I) -> I {return add(a, neg(b))}
sub_c :: proc(a: I, c: f64) -> I {return add_c(a, -c)}

mul :: proc(a, b: I) -> I {
	f := a.value * b.value
	p := a.delta / a.value
	q := b.delta / b.value
	return make_i(f, f * math.sqrt(p * p + q * q))
}
mul_c :: proc(a: I, c: f64) -> I {return make_i(a.value * c, a.delta * c)}
div :: proc(a, b: I) -> I {return mul(a, reciprocal(b))}
div_c :: proc(a: I, c: f64) -> I {return make_i(a.value / c, a.delta / c)}

pow_c :: proc(a: I, c: f64) -> I {
	f := math.pow_f64(a.value, c)
	return make_i(f, f * c * (a.delta / a.value))
}

// each value rounded to 14 significant digits (D74): scientific text with 13 digits after the point, read back;
// %v prints the shortest form, and a whole number gets ".0"
fmt14 :: proc(x: f64) -> string {
	v, _ := strconv.parse_f64(fmt.tprintf("%.13e", x))
	s := fmt.tprintf("%v", v)
	if !strings.contains(s, ".") && !strings.contains(s, "e") {
		return fmt.tprintf("%s.0", s)
	}
	return s
}

str :: proc(a: I) -> string {
	return fmt.tprintf("I(value=%s, delta=%s)", fmt14(a.value), fmt14(a.delta))
}

distance :: proc(p1, p2: [2]I) -> I {
	dx := sub(p1[0], p2[0])
	dy := sub(p1[1], p2[1])
	return pow_c(add(pow_c(dx, 2), pow_c(dy, 2)), 0.5)
}

main :: proc() {
	x1 := make_i(100, 1.1)
	x2 := make_i(200, 2.2)
	y1 := make_i(50, 1.2)
	y2 := make_i(100, 2.3)

	p1 := [2]I{x1, y1}
	p2 := [2]I{x2, y2}
	fmt.println("Distance between points")
	fmt.printfln("  p1: (%s, %s)", str(p1[0]), str(p1[1]))
	fmt.printfln("  and p2: (%s, %s)", str(p2[0]), str(p2[1]))
	fmt.printfln("  = %s", str(distance(p1, p2)))
}
