// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"

// each number rounded to 14 significant digits (D74): scientific text with 13 digits after the point, read back; then the
// shortest form, written like Python's repr: ".0" on a whole number, two exponent digits below 0.0001
num :: proc(x: f64) -> string {
	v, _ := strconv.parse_f64(fmt.tprintf("%.13e", x))
	if v != 0 && abs(v) < 1e-4 {
		return fmt.tprintf("%v", v)
	}
	// %v would switch to an exponent from 1e6 up; write_float puts a "+" before a positive number
	buf: [64]byte
	s := strings.trim_prefix(strconv.write_float(buf[:], v, 'f', -1, 64), "+")
	return fmt.tprintf("%s%s", s, "" if strings.contains(s, ".") else ".0")
}

Complex :: struct {
	r, i: f64,
}

complex_str :: proc(z: Complex) -> string {
	if z.i == 0.0 {return num(z.r)}
	if z.r == 0.0 {return fmt.tprintf("%si", num(z.i))}
	return fmt.tprintf("%s + %si", num(z.r), num(z.i))
}

Equation :: struct {
	a, b, c: f64,
}

equation_str :: proc(eq: Equation) -> string {
	return fmt.tprintf("Equation(%s, %s, %s)", num(eq.a), num(eq.b), num(eq.c))
}

// the two roots as text: "X1,2 = ..." for a double root
quadratic_roots :: proc(eq: Equation) -> string {
	a, b, c := eq.a, eq.b, eq.c
	a2 := a + a
	d := b * b - 4.0 * a * c // discriminant
	if d < 0.0 {
		r := -b / a2
		i := math.sqrt(-d) / a2
		return fmt.tprintf("X1 = %s, X2 = %s", complex_str({r, i}), complex_str({r, -i}))
	}
	// avoid calculating -b +/- sqrt(d), to avoid any
	// subtractive cancellation when it is near zero.
	r := (-b + math.sqrt(d)) / a2 if b < 0.0 else (-b - math.sqrt(d)) / a2
	r2 := c / (a * r)
	if r == r2 {return fmt.tprintf("X1,2 = %s", num(r))}
	return fmt.tprintf("X1 = %s, X2 = %s", num(r), num(r2))
}

main :: proc() {
	equations := []Equation {
		{1.0, 22.0, -1323.0}, // two distinct real roots
		{6.0, -23.0, 20.0}, // with a != 1.0
		{1.0, -1.0e9, 1.0}, // with one root near zero
		{1.0, 2.0, 1.0}, // one real root (double root)
		{1.0, 0.0, 1.0}, // two imaginary roots
		{1.0, 1.0, 1.0}, // two complex roots
	}
	for eq in equations {
		fmt.printf("%s\n%s\n", equation_str(eq), quadratic_roots(eq))
	}
}
