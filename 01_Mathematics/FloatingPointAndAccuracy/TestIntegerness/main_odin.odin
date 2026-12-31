// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A complex number is a (real, imaginary) pair of f64, so the test is the same as main_py.py.
package main

import "core:fmt"
import "core:math"
import "core:strings"

isint :: proc(re: f64, im: f64 = 0) -> bool {
	return im == 0 && !math.is_nan(re) && !math.is_inf(re) && re == math.floor(re)
}

py :: proc(b: bool) -> string {
	return "True" if b else "False"
}

main :: proc() {
	list := [6][2]f64{{1.0, 0}, {2, 0}, {3.0, 0.0}, {4.1, 0}, {3, 4}, {5.6, 0}}
	sb := strings.builder_make()
	defer strings.builder_destroy(&sb)
	strings.write_string(&sb, "[")
	for c, i in list {
		if i > 0 {
			strings.write_string(&sb, ", ")
		}
		strings.write_string(&sb, py(isint(c[0], c[1])))
	}
	strings.write_string(&sb, "]")
	fmt.println(strings.to_string(sb))

	fmt.println(py(isint(25.000000)))
	fmt.println(py(isint(24.999999)))
	fmt.println(py(isint(25.000100)))
	fmt.println(py(isint(-2.1e120)))
	fmt.println(py(isint(-5e-2)))
	fmt.println(py(isint(math.nan_f64())))
	fmt.println(py(isint(math.inf_f64(1))))
	fmt.println(py(isint(5.0, 0.0)))
	fmt.println(py(isint(5, -5)))
}
