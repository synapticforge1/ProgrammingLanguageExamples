// Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
// Transliterated from main_py.py (Rosetta Code has no Odin solution; the ^ operator is left out). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strconv"

Node :: struct {
	op:    u8, // 'n' for a number leaf
	value: f64,
	left:  ^Node,
	right: ^Node,
}

eval :: proc(n: ^Node) -> f64 {
	if n.op == 'n' do return n.value
	a := eval(n.left)
	b := eval(n.right)
	switch n.op {
	case '+': return a + b
	case '-': return a - b
	case '*': return a * b
	}
	return a / b
}

// precedence used when comparing with the operator on the stack (index 1 of main_py's tuple)
stack_prec :: proc(op: u8) -> int {
	if op == '(' do return 0
	if op == '+' || op == '-' do return 2
	return 3
}

// precedence an arriving operator reduces against (index 2 of main_py's tuple)
arrive_prec :: proc(op: u8) -> int {
	if op == '(' do return 8
	if op == '+' || op == '-' do return 2
	return 3
}

Yaccer :: struct {
	operstak:     [dynamic]u8,
	nodestak:     [dynamic]^Node,
	expect_value: bool, // state1 (a value or open paren) versus state2 (an operator or close paren)
}

syntax_err :: proc(char: string) {
	fmt.printf("parse error - near operator \"%s\"\n", char)
}

redeuce :: proc(y: ^Yaccer, precidence: int) {
	for len(y.operstak) > 0 {
		tail_oper := y.operstak[len(y.operstak) - 1]
		if stack_prec(tail_oper) < precidence do break
		pop(&y.operstak)
		vrgt := pop(&y.nodestak)
		vlft := pop(&y.nodestak)
		n := new(Node)
		n^ = Node{op = tail_oper, left = vlft, right = vrgt}
		append(&y.nodestak, n)
	}
}

v :: proc(y: ^Yaccer, val_strg: string) {
	if !y.expect_value {
		syntax_err(val_strg)
		return
	}
	n := new(Node)
	f, _ := strconv.parse_f64(val_strg)
	n^ = Node{op = 'n', value = f}
	append(&y.nodestak, n)
	y.expect_value = false
}

o :: proc(y: ^Yaccer, operchar: u8, text: string) {
	if y.expect_value {
		syntax_err(text)
		return
	}
	redeuce(y, arrive_prec(operchar))
	append(&y.operstak, operchar)
	y.expect_value = true
}

po :: proc(y: ^Yaccer, operchar: u8, text: string) {
	if !y.expect_value {
		syntax_err(text)
		return
	}
	redeuce(y, arrive_prec(operchar))
	append(&y.operstak, operchar)
	y.expect_value = true
}

pc :: proc(y: ^Yaccer, text: string) {
	if y.expect_value {
		syntax_err(text)
		return
	}
	redeuce(y, 1)
	if len(y.operstak) > 0 {
		pop(&y.operstak) // pop off open parenthesis
	} else {
		fmt.println("Error - no open parenthesis matches close parens.")
	}
	y.expect_value = false
}

end :: proc(y: ^Yaccer) -> ^Node {
	redeuce(y, 0)
	return pop(&y.nodestak)
}

lex :: proc(exprssn: string, p: ^Yaccer) -> ^Node {
	bgn := -1
	cp := -1
	for i in 0 ..< len(exprssn) {
		c := exprssn[i]
		cp += 1
		if c == '+' || c == '-' || c == '/' || c == '*' || c == '(' || c == ')' {
			if bgn >= 0 {
				v(p, exprssn[bgn:cp])
				bgn = -1
			}
			if c == '(' {
				po(p, c, exprssn[i:i + 1])
			} else if c == ')' {
				pc(p, exprssn[i:i + 1])
			} else {
				o(p, c, exprssn[i:i + 1])
			}
		} else if c == ' ' || c == '\t' {
			if bgn >= 0 {
				v(p, exprssn[bgn:cp])
				bgn = -1
			}
		} else if c >= '0' && c <= '9' {
			if bgn < 0 do bgn = cp
		} else {
			fmt.println("Invalid character in expression")
			if bgn >= 0 {
				v(p, exprssn[bgn:cp])
				bgn = -1
			}
		}
	}
	if bgn >= 0 {
		v(p, exprssn[bgn:cp + 1])
		bgn = -1
	}
	return end(p)
}

main :: proc() {
	expr := "(1+3)*7"
	y := Yaccer{expect_value = true}
	ast_tree := lex(expr, &y)
	result := eval(ast_tree)
	if result == f64(i64(result)) {
		fmt.printf("%s = %d\n", expr, i64(result))
	} else {
		fmt.printf("%s = %v\n", expr, result)
	}
}
