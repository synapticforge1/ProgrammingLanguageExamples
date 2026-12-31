// Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).
package main

import "core:fmt"

Math_Function :: proc(x: f64) -> f64
Integration_Method :: proc(f: Math_Function, x, h: f64) -> f64

left_rect :: proc(f: Math_Function, x, h: f64) -> f64 {return f(x)}
mid_rect :: proc(f: Math_Function, x, h: f64) -> f64 {return f(x + h / 2)}
right_rect :: proc(f: Math_Function, x, h: f64) -> f64 {return f(x + h)}
trapezium :: proc(f: Math_Function, x, h: f64) -> f64 {return (f(x) + f(x + h)) / 2}
simpson :: proc(f: Math_Function, x, h: f64) -> f64 {return (f(x) + 4 * f(x + h / 2) + f(x + h)) / 6}

cube :: proc(x: f64) -> f64 {return x * x * x}
reciprocal :: proc(x: f64) -> f64 {return 1 / x}
identity :: proc(x: f64) -> f64 {return x}

integrate :: proc(f: Math_Function, a, b: f64, steps: int, meth: Integration_Method) -> f64 {
	h := (b - a) / f64(steps)
	sum: f64 = 0
	for i in 0 ..< steps {sum += meth(f, a + f64(i) * h, h)}
	return h * sum
}

Test_Case :: struct {
	a, b:      f64,
	steps:     int,
	func:      Math_Function,
	func_name: string,
}

Rule :: struct {
	method: Integration_Method,
	name:   string,
}

main :: proc() {
	test_cases := [?]Test_Case {
		{0, 1, 100, cube, "cube"},
		{1, 100, 1000, reciprocal, "reciprocal"},
		{0, 5000, 5_000_000, identity, "identity"},
		{0, 6000, 6_000_000, identity, "identity"},
	}
	rules := [?]Rule {
		{left_rect, "leftRect"},
		{mid_rect, "midRect"},
		{right_rect, "rightRect"},
		{trapezium, "trapezium"},
		{simpson, "simpson"},
	}
	for t in test_cases {
		for note in ([?]string{"steps", "steps and fractions"}) {
			for rule in rules {
				result := integrate(t.func, t.a, t.b, t.steps, rule.method)
				fmt.printf("%s integrated using %s\n", t.func_name, rule.name)
				fmt.printf("  from %.1f to %.1f (%d %s) = %.7f\n", t.a, t.b, t.steps, note, result)
			}
		}
	}
}
