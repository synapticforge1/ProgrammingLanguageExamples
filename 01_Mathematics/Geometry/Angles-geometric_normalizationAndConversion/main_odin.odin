// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:strings"

normalize :: proc(angle: f64, n: f64) -> f64 {
	a := angle
	for a <= -n {a += n}
	for a >= n {a -= n}
	return a
}

normalize_deg :: proc(a: f64) -> f64 {return normalize(a, 360)}
normalize_grad :: proc(a: f64) -> f64 {return normalize(a, 400)}
normalize_mil :: proc(a: f64) -> f64 {return normalize(a, 6400)}
normalize_rad :: proc(a: f64) -> f64 {return normalize(a, 2 * math.PI)}
deg_to_grad :: proc(a: f64) -> f64 {return a * 10 / 9}
deg_to_mil :: proc(a: f64) -> f64 {return a * 160 / 9}
deg_to_rad :: proc(a: f64) -> f64 {return a * math.PI / 180}
grad_to_deg :: proc(a: f64) -> f64 {return a * 9 / 10}
grad_to_mil :: proc(a: f64) -> f64 {return a * 16}
grad_to_rad :: proc(a: f64) -> f64 {return a * math.PI / 200}
mil_to_deg :: proc(a: f64) -> f64 {return a * 9 / 160}
mil_to_grad :: proc(a: f64) -> f64 {return a / 16}
mil_to_rad :: proc(a: f64) -> f64 {return a * math.PI / 3200}
rad_to_deg :: proc(a: f64) -> f64 {return a * 180 / math.PI}
rad_to_grad :: proc(a: f64) -> f64 {return a * 200 / math.PI}
rad_to_mil :: proc(a: f64) -> f64 {return a * 3200 / math.PI}
identity :: proc(a: f64) -> f64 {return a}

// Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
// double, its exact error e comes from Dekker's two-product (no fma needed).
fmt_angle :: proc(x: f64) -> string {
	a := abs(x)
	p := a * 10000.0
	c := 134217729.0 * a
	ah := c - (c - a)
	al := a - ah
	e := (ah * 10000.0 - p) + al * 10000.0
	n := i64(p)
	t := (p - f64(n)) - 0.5
	if t > 0 || (t == 0 && e > 0) {
		n += 1
	} else if t == 0 && e == 0 && n % 2 == 1 {
		n += 1
	}
	frac := fmt.tprintf("%04d", n % 10000)
	frac = strings.trim_right(frac, "0")
	if len(frac) == 0 {frac = "0"}
	return fmt.tprintf("%s%d.%s", x < 0 ? "-" : "", n / 10000, frac)
}

main :: proc() {
	angles := [12]f64{-2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 399, 6399, 1000000}
	names := [4]string{"Degrees", "Gradians", "Mils", "Radians"}
	normal := [4]proc(a: f64) -> f64{normalize_deg, normalize_grad, normalize_mil, normalize_rad}
	convert := [4][4]proc(a: f64) -> f64{
		{identity, deg_to_grad, deg_to_mil, deg_to_rad},
		{grad_to_deg, identity, grad_to_mil, grad_to_rad},
		{mil_to_deg, mil_to_grad, identity, mil_to_rad},
		{rad_to_deg, rad_to_grad, rad_to_mil, identity},
	}
	fmt.printfln("%-16s%-16s%-16s%-16s%-16s%-16s%s", "Angle", "Normalized", "Unit", "Degrees", "Gradians", "Mils", "Radians")
	for angle in angles {
		for i in 0 ..< 4 {
			n := normal[i](angle)
			fmt.printf("%-16s%-16s%-16s", fmt_angle(angle), fmt_angle(n), names[i])
			for j in 0 ..< 4 {
				if j < 3 {
					fmt.printf("%-16s", fmt_angle(convert[i][j](n)))
				} else {
					fmt.printfln("%s", fmt_angle(convert[i][j](n)))
				}
			}
		}
	}
}
