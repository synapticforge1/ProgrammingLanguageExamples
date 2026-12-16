// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

Entry :: struct {
	prec: int,
	expr: string,
	rep:  string,
}

N_PREC :: 9

op_info :: proc(tok: string) -> (prec: int, r_assoc: bool, ok: bool) {
	switch tok {
	case "^":
		return 4, true, true
	case "*", "/":
		return 3, false, true
	case "+", "-":
		return 2, false, true
	}
	return 0, false, false
}

parse_rpn :: proc(e: string) -> string {
	stack: [dynamic]Entry
	fmt.println("TOKEN  STACK")
	for tok in strings.fields(e) {
		if p, r_assoc, ok := op_info(tok); ok {
			rhs := pop(&stack)
			lhs := &stack[len(stack) - 1]
			l := lhs.expr
			if lhs.prec < p || (lhs.prec == p && r_assoc) {
				l = fmt.aprintf("(%s)", l)
			}
			r := rhs.expr
			if rhs.prec < p || (rhs.prec == p && !r_assoc) {
				r = fmt.aprintf("(%s)", r)
			}
			lhs.rep = fmt.aprintf("Node(%s,'%s',%s)", rhs.rep, tok, lhs.rep)
			lhs.expr = fmt.aprintf("%s %s %s", l, tok, r)
			lhs.prec = p
		} else {
			append(&stack, Entry{N_PREC, tok, fmt.aprintf("'%s'", tok)})
		}
		reps := make([]string, len(stack), context.temp_allocator)
		for e, i in stack {
			reps[i] = e.rep
		}
		fmt.printfln("%-7s[%s]", tok, strings.join(reps, ", ", context.temp_allocator))
	}
	return stack[0].expr
}

main :: proc() {
	tests := [?]string{"3 4 2 * 1 5 - 2 3 ^ ^ / +", "1 2 + 3 4 + ^ 5 6 + ^"}
	for t, i in tests {
		if i > 0 {
			fmt.println()
		}
		result := parse_rpn(t)
		fmt.printfln("Input:  %s", t)
		fmt.printfln("Output: %s", result)
	}
}
