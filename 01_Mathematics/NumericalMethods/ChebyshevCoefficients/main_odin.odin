// Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The last column checks |approx - func(x)| < 1e-12: the digits of the difference itself (up to 4.7e-13) depend on the rounding of the math library (D74).
package main

import "core:fmt"
import "core:math"

N :: 10

test_func :: proc(x: f64) -> f64 {
	return math.cos(x)
}

mapper :: proc(x, min_x, max_x, min_to, max_to: f64) -> f64 {
	return (x - min_x) / (max_x - min_x) * (max_to - min_to) + min_to
}

cheb_coef :: proc(func: proc(x: f64) -> f64, min_val, max_val: f64) -> (coef: [N]f64) {
	for i in 0 ..< N {
		// Nodes are calculated on the interval [-1, 1] then mapped to [min, max]
		node := math.cos(math.PI * (f64(i) + 0.5) / N)
		f := func(mapper(node, -1, 1, min_val, max_val)) * 2 / N
		for j in 0 ..< N {
			coef[j] += f * math.cos(math.PI * f64(j) * (f64(i) + 0.5) / N)
		}
	}
	return
}

cheb_approx :: proc(x: f64, min_val, max_val: f64, coef: []f64) -> f64 {
	x_mapped := mapper(x, min_val, max_val, -1, 1)
	if len(coef) == 0 {return 0}
	if len(coef) == 1 {return coef[0] / 2}

	p0 := 1.0 // T_0(x)
	p1 := x_mapped // T_1(x)
	res := coef[0] / 2 + coef[1] * p1

	two_x := 2 * x_mapped
	for c in coef[2:] {
		p2 := two_x * p1 - p0
		res += c * p2
		p0, p1 = p1, p2
	}
	return res
}

main :: proc() {
	min_v, max_v := 0.0, 1.0
	c := cheb_coef(test_func, min_v, max_v)

	fmt.println("Approximation:\n\t x \t func(x) \t approx \t |diff| < 1e-12")
	for i in 0 ..= 20 {
		x := mapper(f64(i), 0.0, 20.0, min_v, max_v)
		f := test_func(x)
		approx := cheb_approx(x, min_v, max_v, c[:])
		fmt.printfln("\t%.3f \t%.10f \t%.10f \t%s", x, f, approx, "yes" if abs(approx - f) < 1e-12 else "no")
	}
}
