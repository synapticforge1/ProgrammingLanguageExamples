// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (Rosetta Code has no V solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
// V has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
struct Evaluator {
	s string
	a int
	b int
mut:
	pos int
}

fn (mut e Evaluator) peek() u8 {
	for e.pos < e.s.len && e.s[e.pos] == ` ` {
		e.pos++
	}
	if e.pos < e.s.len {
		return e.s[e.pos]
	}
	return 0
}

fn (mut e Evaluator) unary() int {
	c := e.peek()
	if c == `-` {
		e.pos++
		return -e.unary()
	}
	if c >= `0` && c <= `9` {
		mut n := 0
		for e.pos < e.s.len && e.s[e.pos] >= `0` && e.s[e.pos] <= `9` {
			n = n * 10 + int(e.s[e.pos] - `0`)
			e.pos++
		}
		return n
	}
	if c >= `a` && c <= `z` {
		start := e.pos
		for e.pos < e.s.len && e.s[e.pos] >= `a` && e.s[e.pos] <= `z` {
			e.pos++
		}
		name := e.s[start..e.pos]
		if name == 'abs' {
			if e.peek() != `(` {
				panic('expected (')
			}
			e.pos++
			v := e.expr()
			if e.peek() != `)` {
				panic('expected )')
			}
			e.pos++
			return if v < 0 { -v } else { v }
		}
		if name == 'a' {
			return e.a
		}
		if name == 'b' {
			return e.b
		}
		panic('unknown name ' + name)
	}
	panic('unexpected character')
}

fn (mut e Evaluator) expr() int {
	mut v := e.unary()
	for e.peek() == `*` {
		e.pos++
		v *= e.unary()
	}
	return v
}

fn (mut e Evaluator) run() int {
	v := e.expr()
	if e.peek() != 0 {
		panic('trailing input')
	}
	return v
}

fn main() {
	a := -5
	b := 7
	mut e := Evaluator{
		s: 'abs(a * b)'
		a: a
		b: b
	}
	println(e.run())
}
