// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data and output format (per-token trace in main_py's format, D56; no spaces inside parentheses). See ATTRIBUTION.md.
// Each stack entry keeps its expression text and the precedence
// of its outermost operator (atoms are precedence 5). Applying an
// operator of precedence p parenthesizes a child when the child's
// precedence is lower than p, or equal to p on the side where the
// operator is not associative (^ is right-associative, the rest
// left).

struct Expr {
	text string
	prec int
	rep  string
}

fn precedence(op string) int {
	return match op {
		'^' { 4 }
		'*', '/' { 3 }
		'+', '-' { 2 }
		else { 0 }
	}
}

fn wrap(e Expr, op string, is_left bool) string {
	p := precedence(op)
	mut need := e.prec < p
	if e.prec == p {
		if is_left && op == '^' {
			need = true
		}
		if !is_left && op != '^' {
			need = true
		}
	}
	if need {
		return '(${e.text})'
	}
	return e.text
}

fn convert(rpn string) string {
	tokens := rpn.split(' ')
	mut stack := []Expr{}
	println('TOKEN  STACK')
	for tok in tokens {
		if tok in ['+', '-', '*', '/', '^'] {
			right := stack.pop()
			left := stack.pop()
			l := wrap(left, tok, true)
			r := wrap(right, tok, false)
			stack << Expr{'${l} ${tok} ${r}', precedence(tok), "Node(${right.rep},'${tok}',${left.rep})"}
		} else {
			stack << Expr{tok, 5, "'${tok}'"}
		}
		mut shown := []string{}
		for e in stack {
			shown << e.rep
		}
		println('${tok:-7s}[${shown.join(', ')}]')
	}
	return stack[0].text
}

fn main() {
	inputs := ['3 4 2 * 1 5 - 2 3 ^ ^ / +', '1 2 + 3 4 + ^ 5 6 + ^']
	for i, rpn in inputs {
		if i > 0 {
			println('')
		}
		result := convert(rpn)
		println('Input:  ${rpn}')
		println('Output: ${result}')
	}
}
