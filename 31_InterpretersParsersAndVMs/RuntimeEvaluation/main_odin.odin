// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (Rosetta Code has no Odin solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
package main

import "core:fmt"

src: string
pos: int
va, vb: int

peek :: proc() -> u8 {
	for pos < len(src) && src[pos] == ' ' {
		pos += 1
	}
	return src[pos] if pos < len(src) else 0
}

is_digit :: proc(c: u8) -> bool { return c >= '0' && c <= '9' }
is_alpha :: proc(c: u8) -> bool { return c >= 'a' && c <= 'z' }

unary :: proc() -> int {
	c := peek()
	if c == '-' {
		pos += 1
		return -unary()
	}
	if is_digit(c) {
		n := 0
		for pos < len(src) && is_digit(src[pos]) {
			n = n * 10 + int(src[pos] - '0')
			pos += 1
		}
		return n
	}
	if is_alpha(c) {
		start := pos
		for pos < len(src) && is_alpha(src[pos]) {
			pos += 1
		}
		name := src[start:pos]
		if name == "abs" {
			assert(peek() == '(', "expected (")
			pos += 1
			v := expr()
			assert(peek() == ')', "expected )")
			pos += 1
			return -v if v < 0 else v
		}
		if name == "a" {
			return va
		}
		if name == "b" {
			return vb
		}
		panic("unknown name")
	}
	panic("unexpected character")
}

expr :: proc() -> int {
	v := unary()
	for peek() == '*' {
		pos += 1
		v *= unary()
	}
	return v
}

evaluate :: proc(text: string, a, b: int) -> int {
	src = text
	pos = 0
	va = a
	vb = b
	v := expr()
	assert(peek() == 0, "trailing input")
	return v
}

main :: proc() {
	a, b := -5, 7
	fmt.println(evaluate("abs(a * b)", a, b))
}
