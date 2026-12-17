// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin has no eval, so a small recursive-descent evaluator reads the infix text (single-letter variables; & binds tighter than ^, ^ tighter than |; parentheses).
package main

import "core:fmt"
import "core:os"
import "core:strings"

Evaluator :: struct {
	text: string,
	env:  [256]int,
	pos:  int,
}

peek :: proc(e: ^Evaluator) -> u8 {
	for e.pos < len(e.text) && e.text[e.pos] == ' ' {
		e.pos += 1
	}
	return e.text[e.pos] if e.pos < len(e.text) else 0
}

parse_or :: proc(e: ^Evaluator) -> int {
	v := parse_xor(e)
	for peek(e) == '|' {
		e.pos += 1
		v |= parse_xor(e)
	}
	return v
}

parse_xor :: proc(e: ^Evaluator) -> int {
	v := parse_and(e)
	for peek(e) == '^' {
		e.pos += 1
		v ~= parse_and(e)
	}
	return v
}

parse_and :: proc(e: ^Evaluator) -> int {
	v := parse_atom(e)
	for peek(e) == '&' {
		e.pos += 1
		v &= parse_atom(e)
	}
	return v
}

parse_atom :: proc(e: ^Evaluator) -> int {
	c := peek(e)
	e.pos += 1
	if c == '(' {
		v := parse_or(e)
		peek(e)
		e.pos += 1 // the closing parenthesis
		return v
	}
	return e.env[c]
}

main :: proc() {
	// all of stdin is read first, then taken one line per prompt
	all: [dynamic]u8
	buf: [4096]u8
	for {
		count, _ := os.read(os.stdin, buf[:])
		if count <= 0 {
			break
		}
		append(&all, ..buf[:count])
	}
	rest := string(all[:])
	for {
		fmt.print("\nBoolean expression: ")
		line, _ := strings.split_lines_iterator(&rest)
		bexp := strings.trim_space(line)
		if len(bexp) == 0 {
			break
		}
		names: [26]u8
		n := 0
		for i in 0 ..< len(bexp) {
			c := bexp[i]
			if c < 'A' || c > 'Z' {
				continue
			}
			seen := false
			for j in 0 ..< n {
				if names[j] == c {
					seen = true
				}
			}
			if !seen {
				names[n] = c
				n += 1
			}
		}
		fmt.println()
		for i in 0 ..< n {
			if i > 0 {
				fmt.print(" ")
			}
			fmt.printf("%c", names[i])
		}
		fmt.printfln(" : %s", bexp)
		for mask in 0 ..< (1 << uint(n)) {
			ev := Evaluator{text = bexp}
			for i in 0 ..< n {
				v := (mask >> uint(n - 1 - i)) & 1
				ev.env[names[i]] = v
				if i > 0 {
					fmt.print(" ")
				}
				fmt.printf("%d", v)
			}
			fmt.printfln(" : %d", parse_or(&ev))
		}
	}
	fmt.println("\nThank you")
}
