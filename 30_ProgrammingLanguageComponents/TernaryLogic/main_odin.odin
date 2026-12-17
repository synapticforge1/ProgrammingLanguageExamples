// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A trit is -1 (FALSE), 0 (MAYBE) or 1 (TRUE): and is the minimum, or the maximum, not the negation.
package main

import "core:fmt"

Trit :: int

t_not :: proc(a: Trit) -> Trit { return -a }
t_and :: proc(a, b: Trit) -> Trit { return a < b ? a : b }
t_or :: proc(a, b: Trit) -> Trit { return a > b ? a : b }
// exclusive-or: the negation of equivalence (the product)
t_xor :: proc(a, b: Trit) -> Trit { return -(a * b) }

// the operand form pads TRUE to five columns, as the other languages print it
pad :: proc(a: Trit) -> string { return a == 1 ? "TRUE " : (a == -1 ? "FALSE" : "MAYBE") }
res :: proc(a: Trit) -> string { return a == 1 ? "TRUE" : (a == -1 ? "FALSE" : "MAYBE") }

values := [3]Trit{-1, 1, 0}

show_op :: proc(f: proc(a, b: Trit) -> Trit, name, sym: string) {
	fmt.printf("\nTrit logical %s, '%s'\n", name, sym)
	for a in values {
		for b in values {
			fmt.printf("  %s %s %s = %s\n", pad(a), sym, pad(b), res(f(a, b)))
		}
	}
}

main :: proc() {
	fmt.printf("\nTrit logical inverse, '~'\n")
	for a in values {
		fmt.printf("  ~%s = %s\n", pad(a), res(t_not(a)))
	}
	show_op(t_and, "and", "&")
	show_op(t_or, "or", "|")
	show_op(t_xor, "exclusive-or", "^")
}
