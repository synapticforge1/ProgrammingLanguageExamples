// Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Arithmetic evaluation (Rosetta Code): parse an arithmetic
// expression into an abstract syntax tree with a recursive-descent
// parser (conventional precedence, parentheses, unary minus), then
// evaluate by walking the AST. Nodes live in an arena.
import math

struct Ast {
mut:
	kind  string // 'num', '+', '-', '*', '/'
	value f64
	left  int = -1
	right int = -1
}

struct Parser {
	src string
mut:
	pos   int
	arena []Ast
}

fn (mut p Parser) skip_ws() {
	for p.pos < p.src.len && p.src[p.pos].is_space() {
		p.pos++
	}
}

fn (mut p Parser) add(node Ast) int {
	p.arena << node
	return p.arena.len - 1
}

// expr := term (('+'|'-') term)*
fn (mut p Parser) parse_expr() int {
	mut lhs := p.parse_term()
	for {
		p.skip_ws()
		if p.pos >= p.src.len || (p.src[p.pos].ascii_str() != '+' && p.src[p.pos].ascii_str() != '-') {
			return lhs
		}
		op := p.src[p.pos].ascii_str()
		p.pos++
		rhs := p.parse_term()
		lhs = p.add(Ast{
			kind: op
			left: lhs
			right: rhs
		})
	}
	return lhs
}

// term := factor (('*'|'/') factor)*
fn (mut p Parser) parse_term() int {
	mut lhs := p.parse_factor()
	for {
		p.skip_ws()
		if p.pos >= p.src.len || (p.src[p.pos].ascii_str() != '*' && p.src[p.pos].ascii_str() != '/') {
			return lhs
		}
		op := p.src[p.pos].ascii_str()
		p.pos++
		rhs := p.parse_factor()
		lhs = p.add(Ast{
			kind: op
			left: lhs
			right: rhs
		})
	}
	return lhs
}

// factor := number | '(' expr ')' | '-' factor
fn (mut p Parser) parse_factor() int {
	p.skip_ws()
	if p.pos < p.src.len && p.src[p.pos].ascii_str() == '-' {
		p.pos++
		inner := p.parse_factor()
		neg := p.add(Ast{
			kind: 'num'
			value: -1
		})
		return p.add(Ast{
			kind: '*'
			left: neg
			right: inner
		})
	}
	if p.pos < p.src.len && p.src[p.pos].ascii_str() == '(' {
		p.pos++
		inner := p.parse_expr()
		p.skip_ws()
		assert p.pos < p.src.len && p.src[p.pos].ascii_str() == ')'
		p.pos++
		return inner
	}
	mut start := p.pos
	for p.pos < p.src.len && (p.src[p.pos].is_digit() || p.src[p.pos].ascii_str() == '.') {
		p.pos++
	}
	assert p.pos > start
	v := p.src[start..p.pos].f64()
	return p.add(Ast{
		kind: 'num'
		value: v
	})
}

fn (p Parser) eval(node int) f64 {
	n := p.arena[node]
	match n.kind {
		'num' { return n.value }
		'+' { return p.eval(n.left) + p.eval(n.right) }
		'-' { return p.eval(n.left) - p.eval(n.right) }
		'*' { return p.eval(n.left) * p.eval(n.right) }
		'/' { return p.eval(n.left) / p.eval(n.right) }
		else { panic('bad node') }
	}
}

fn evaluate(src string) f64 {
	mut p := Parser{
		src: src
	}
	root := p.parse_expr()
	p.skip_ws()
	assert p.pos == p.src.len
	return p.eval(root)
}

fn main() {
	expr := '(1+3)*7'
	got := evaluate(expr)
	// Print a whole number without ".0", as the other languages do
	if got == math.floor(got) {
		println('${expr} = ${i64(got)}')
	} else {
		println('${expr} = ${got}')
	}
}
