// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output. See ATTRIBUTION.md.
// Converts the space-separated infix input to RPN, recording the operator
// stack and output queue after every step. Precedence:
// ^ (4, right), * / (3, left), + - (2, left).

fn precedence(op string) int {
	return match op {
		'^' { 4 }
		'*', '/' { 3 }
		'+', '-' { 2 }
		else { 0 }
	}
}

fn is_right_assoc(op string) bool {
	return op == '^'
}

fn is_operator(tok string) bool {
	return tok in ['+', '-', '*', '/', '^']
}

fn main() {
	input := '3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3'
	tokens := input.split(' ')
	mut output := []string{}
	mut stack := []string{}
	// the steps: token, action, RPN output, operator stack, notes
	mut table := [['TOKEN', 'ACTION', 'RPN OUTPUT', 'OP STACK', 'NOTES']]
	println("For infix expression: '${input}'\n")
	for tok in tokens {
		if is_operator(tok) {
			mut v := tok
			mut note := 'Pop ops from stack to output'
			for stack.len > 0 {
				top := stack[stack.len - 1]
				if !is_operator(top) {
					break
				}
				if precedence(top) > precedence(tok)
					|| (precedence(top) == precedence(tok) && !is_right_assoc(tok)) {
					output << stack.pop()
					table << [v, '(Pop op)', output.join(' '), stack.join(' '), note]
					v = ''
					note = ''
				} else {
					break
				}
			}
			stack << tok
			table << [v, 'Push op token to stack', output.join(' '), stack.join(' '), '']
		} else if tok == '(' {
			stack << tok
			table << [tok, 'Push op token to stack', output.join(' '), stack.join(' '), '']
		} else if tok == ')' {
			mut v := tok
			mut note := 'Pop ops from stack to output'
			for stack.len > 0 && stack[stack.len - 1] != '(' {
				output << stack.pop()
				table << [v, '(Pop op)', output.join(' '), stack.join(' '), note]
				v = ''
				note = ''
			}
			stack.pop() // discard '('
			table << [v, '(Pop & discard "(")', output.join(' '), stack.join(' '), note]
			table << [v, 'Discard ")"', output.join(' '), stack.join(' '), '']
		} else {
			output << tok
			table << [tok, 'Add number to output', output.join(' '), stack.join(' '), '']
		}
	}
	mut drain := 'Drain stack to output'
	for stack.len > 0 {
		output << stack.pop()
		table << ['', '(Pop op)', output.join(' '), stack.join(' '), drain]
		drain = ''
	}
	mut widths := [0, 0, 0, 0, 0]
	for r in table {
		for i, c in r {
			if c.len > widths[i] {
				widths[i] = c.len
			}
		}
	}
	mut head := []string{}
	for i, c in table[0] {
		pad := widths[i] - c.len
		head << ' '.repeat(pad / 2) + c + ' '.repeat(pad - pad / 2)
	}
	println(head.join(' '))
	for r in table[1..] {
		mut cells := []string{}
		for i, c in r {
			cells << c + ' '.repeat(widths[i] - c.len)
		}
		println(cells.join(' '))
	}
	println("\n The final output RPN is: '${output.join(' ')}'")
}
