// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

// the steps: token, action, RPN output, operator stack, notes
Row :: [5]string

prec :: proc(t: string) -> (p: int, ok: bool) {
	switch t {
	case "^": return 4, true
	case "*", "/": return 3, true
	case "+", "-": return 2, true
	case "(": return 9, true
	case ")": return 0, true
	}
	return 0, false
}

row :: proc(table: ^[dynamic]Row, v, action: string, note: string, outq, stack: []string) {
	append(table, Row{v, action, strings.join(outq, " "), strings.join(stack, " "), note})
}

shunting :: proc(tokens: []string) -> [dynamic]Row {
	outq: [dynamic]string
	stack: [dynamic]string
	table: [dynamic]Row
	append(&table, Row{"TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES"})
	for token in tokens {
		p1, is_op := prec(token)
		if !is_op {
			append(&outq, token)
			row(&table, token, "Add number to output", "", outq[:], stack[:])
			continue
		}
		right := token == "^"
		v := token
		note := "Pop ops from stack to output"
		for len(stack) > 0 {
			t2 := stack[len(stack) - 1]
			p2, _ := prec(t2)
			if !((!right && p1 <= p2) || (right && p1 < p2)) {
				break
			}
			if token != ")" && t2 == "(" {
				break
			}
			pop(&stack)
			if t2 != "(" {
				append(&outq, t2)
				row(&table, v, "(Pop op)", note, outq[:], stack[:])
				v = ""
				note = ""
			} else {
				row(&table, v, "(Pop & discard \"(\")", note, outq[:], stack[:])
				break
			}
		}
		if token != ")" {
			append(&stack, token)
			row(&table, v, "Push op token to stack", "", outq[:], stack[:])
		} else {
			row(&table, v, "Discard \")\"", "", outq[:], stack[:])
		}
	}
	note := "Drain stack to output"
	for len(stack) > 0 {
		append(&outq, pop(&stack))
		row(&table, "", "(Pop op)", note, outq[:], stack[:])
		note = ""
	}
	return table
}

pad :: proc(n: int) {
	for _ in 0 ..< n {
		fmt.print(" ")
	}
}

main :: proc() {
	infix := "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3"
	fmt.printf("For infix expression: '%s'\n\n", infix)
	table := shunting(strings.fields(infix))
	widths: [5]int
	for r in table {
		for c, i in r {
			widths[i] = max(widths[i], len(c))
		}
	}
	for c, i in table[0] {
		if i > 0 {
			fmt.print(" ")
		}
		p := widths[i] - len(c)
		pad(p / 2)
		fmt.print(c)
		pad(p - p / 2)
	}
	fmt.println()
	for r in table[1:] {
		for c, i in r {
			if i > 0 {
				fmt.print(" ")
			}
			fmt.print(c)
			pad(widths[i] - len(c))
		}
		fmt.println()
	}
	fmt.printf("\n The final output RPN is: '%s'\n", table[len(table) - 1][2])
}
