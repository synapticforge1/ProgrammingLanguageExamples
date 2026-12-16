// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// V has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
struct Parser {
	s   string
	env map[string]i64
mut:
	pos int
}

fn is_digit(c u8) bool {
	return c >= `0` && c <= `9`
}

fn is_alpha(c u8) bool {
	return (c >= `a` && c <= `z`) || (c >= `A` && c <= `Z`) || c == `_`
}

fn (mut p Parser) skip() {
	for p.pos < p.s.len && p.s[p.pos] == ` ` {
		p.pos++
	}
}

fn (mut p Parser) parse_atom() i64 {
	p.skip()
	if p.pos < p.s.len && is_digit(p.s[p.pos]) {
		mut v := i64(0)
		for p.pos < p.s.len && is_digit(p.s[p.pos]) {
			v = v * 10 + i64(p.s[p.pos] - `0`)
			p.pos++
		}
		return v
	}
	if p.pos < p.s.len && is_alpha(p.s[p.pos]) {
		start := p.pos
		for p.pos < p.s.len && (is_alpha(p.s[p.pos]) || is_digit(p.s[p.pos])) {
			p.pos++
		}
		name := p.s[start..p.pos]
		if name !in p.env {
			panic('unbound name')
		}
		return p.env[name]
	}
	if p.pos < p.s.len && p.s[p.pos] == `(` {
		p.pos++
		v := p.parse_power()
		p.skip()
		if p.pos >= p.s.len || p.s[p.pos] != `)` {
			panic('expected )')
		}
		p.pos++
		return v
	}
	panic('syntax error')
}

// power := atom [ "**" power ]   (right associative)
fn (mut p Parser) parse_power() i64 {
	base := p.parse_atom()
	p.skip()
	if p.pos + 1 < p.s.len && p.s[p.pos] == `*` && p.s[p.pos + 1] == `*` {
		p.pos += 2
		e := p.parse_power()
		mut r := i64(1)
		for _ in 0 .. e {
			r *= base
		}
		return r
	}
	return base
}

fn eval_in(code string, env map[string]i64) i64 {
	mut p := Parser{
		s:   code
		env: env
	}
	v := p.parse_power()
	p.skip()
	if p.pos != code.len {
		panic('trailing input')
	}
	return v
}

fn eval_with_x(code string, a i64, b i64) i64 {
	return eval_in(code, {
		'x': b
	}) - eval_in(code, {
		'x': a
	})
}

fn main() {
	println(eval_with_x('2 ** x', 3, 5))
}
