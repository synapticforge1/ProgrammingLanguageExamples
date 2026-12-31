// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"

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

hypotenuse :: proc(leg, other_leg: f64) -> f64 {
	return math.sqrt(leg * leg + other_leg * other_leg)
}

Vector :: struct {
	slope, length: f64,
}

angle :: proc(v: Vector) -> f64 {return math.atan(v.slope)}
vx :: proc(v: Vector) -> f64 {return v.length * math.sin(angle(v))}
vy :: proc(v: Vector) -> f64 {return v.length * math.cos(angle(v))}

add :: proc(a, b: Vector) -> Vector {
	new_x := vx(a) + vx(b)
	new_y := vy(a) + vy(b)
	return Vector{new_y / new_x, hypotenuse(new_x, new_y)}
}

neg :: proc(a: Vector) -> Vector {
	return Vector{a.slope, -a.length}
}

sub :: proc(a, b: Vector) -> Vector {
	return add(a, neg(b))
}

mul :: proc(a: Vector, scalar: f64) -> Vector {
	return Vector{a.slope, a.length * scalar}
}

div :: proc(a: Vector, scalar: f64) -> Vector {
	return mul(a, 1 / scalar)
}

show :: proc(v: Vector) {
	fmt.printfln("Vector(slope=%s, length=%s)", fmt14(v.slope), fmt14(v.length))
}

main :: proc() {
	v1 := Vector{1, 1}

	fmt.println("Pretty print:")
	show(v1)
	fmt.println()

	fmt.println("Addition:")
	v2 := add(v1, v1)
	show(v2)
	fmt.println()

	fmt.println("Subtraction:")
	show(sub(v2, v1))
	fmt.println()

	fmt.println("Multiplication:")
	show(mul(v1, 2))
	fmt.println()

	fmt.println("Division:")
	show(div(v2, 2))
}
