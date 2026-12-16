// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Python's float repr: strconv's shortest float text, with ".0" added to whole numbers.
package main

import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"

repr :: proc(v: f64) -> string {
	buf: [64]byte
	s := strconv.write_float(buf[:], v, 'f', -1, 64)
	if s[0] == '+' { s = s[1:] }
	if !strings.contains(s, ".") { return fmt.tprintf("%s.0", s) }
	return strings.clone(s, context.temp_allocator)
}

main :: proc() {
	a: [dynamic]f64
	for c in strings.split("3 4 2 * 1 5 - 2 3 ^ ^ / +", " ", context.temp_allocator) {
		switch c {
		case "+", "-", "*", "/", "^":
			x := pop(&a)
			y := pop(&a)
			switch c {
			case "+": append(&a, y + x)
			case "-": append(&a, y - x)
			case "*": append(&a, y * x)
			case "/": append(&a, y / x)
			case "^": append(&a, math.pow(y, x))
			}
		case:
			v, _ := strconv.parse_f64(c)
			append(&a, v)
		}
		fmt.printf("%s [", c)
		for v, i in a {
			if i > 0 { fmt.print(", ") }
			fmt.print(repr(v))
		}
		fmt.println("]")
	}
}
