// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the infix expressions are read from stdin with the shared prompt (an empty line or end of input ends the loop) instead of the command line, with upper-case variables, and the table prints in the shared format (0 and 1, " : ", first row all 0).
import os

// Truth table in V.
// Parses a Boolean infix expression (variables are single letters;
// operators: ~ not, & and, ^ xor, | or, -> implies, with the usual
// precedence ~ > & > ^ > | > ->, -> right-associative; parentheses
// override) and prints its full truth table. Expressions come from
// the command line, or the three demonstrations below when no
// argument is given.

struct Parser {
	tokens []string
mut:
	pos int
}

fn tokenize(expr string) []string {
	mut tokens := []string{}
	mut i := 0
	for i < expr.len {
		ch := expr[i]
		if ch == ` ` || ch == `\t` {
			i++
		} else if ch in [`(`, `)`, `~`, `&`, `|`, `^`] {
			tokens << ch.ascii_str()
			i++
		} else if ch == `-` && i + 1 < expr.len && expr[i + 1] == `>` {
			tokens << '->'
			i += 2
		} else {
			tokens << ch.ascii_str()
			i++
		}
	}
	return tokens
}

// Grammar (each function evaluates under the current assignment):
//   imply  := or_expr ('->' imply)?
//   or     := xor_expr ('|' xor_expr)*
//   xor    := and_expr ('^' and_expr)*
//   and    := unary ('&' unary)*
//   unary  := '~' unary | atom
//   atom   := var | '(' imply ')'
struct Evaluator {
	Parser
	assign map[string]bool
}

fn (mut e Evaluator) parse_imply() bool {
	mut lhs := e.parse_or()
	if e.pos < e.tokens.len && e.tokens[e.pos] == '->' {
		e.pos++
		rhs := e.parse_imply()
		return !lhs || rhs
	}
	return lhs
}

fn (mut e Evaluator) parse_or() bool {
	mut lhs := e.parse_xor()
	for e.pos < e.tokens.len && e.tokens[e.pos] == '|' {
		e.pos++
		rhs := e.parse_xor()
		lhs = lhs || rhs
	}
	return lhs
}

fn (mut e Evaluator) parse_xor() bool {
	mut lhs := e.parse_and()
	for e.pos < e.tokens.len && e.tokens[e.pos] == '^' {
		e.pos++
		rhs := e.parse_and()
		lhs = lhs != rhs
	}
	return lhs
}

fn (mut e Evaluator) parse_and() bool {
	mut lhs := e.parse_unary()
	for e.pos < e.tokens.len && e.tokens[e.pos] == '&' {
		e.pos++
		rhs := e.parse_unary()
		lhs = lhs && rhs
	}
	return lhs
}

fn (mut e Evaluator) parse_unary() bool {
	if e.pos < e.tokens.len && e.tokens[e.pos] == '~' {
		e.pos++
		return !e.parse_unary()
	}
	return e.parse_atom()
}

fn (mut e Evaluator) parse_atom() bool {
	tok := e.tokens[e.pos]
	e.pos++
	if tok == '(' {
		v := e.parse_imply()
		e.pos++ // consume ')'
		return v
	}
	return e.assign[tok]
}

fn variables_of(tokens []string) []string {
	mut vars := []string{}
	for t in tokens {
		if t.len == 1 && t[0] >= `A` && t[0] <= `Z` && t !in vars {
			vars << t
		}
	}
	vars.sort()
	return vars
}

fn truth_table(expr string) {
	tokens := tokenize(expr)
	vars := variables_of(tokens)
	println('')
	println(vars.join(' ') + ' : ${expr}')
	n := vars.len
	for mask in 0 .. (1 << u32(n)) {
		mut assign := map[string]bool{}
		mut row := []string{}
		for i, v in vars {
			val := (mask >> u32(n - 1 - i)) & 1 == 1 // first row all-false
			assign[v] = val
			row << if val { '1' } else { '0' }
		}
		mut ev := Evaluator{
			Parser: Parser{
				tokens: tokens
			}
			assign: assign
		}
		result := ev.parse_imply()
		println(row.join(' ') + ' : ' + if result { '1' } else { '0' })
	}
}

fn main() {
	for {
		print('\nBoolean expression: ')
		os.flush()
		expr := os.get_line().trim_space()
		if expr == '' {
			break
		}
		truth_table(expr)
	}
	println('\nThank you')
}
