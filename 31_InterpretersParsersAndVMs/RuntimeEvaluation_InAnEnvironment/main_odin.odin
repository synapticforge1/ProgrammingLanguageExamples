// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
package main

import "core:fmt"

Parser :: struct {
	s:   string,
	pos: int,
	env: map[string]i64,
}

is_digit :: proc(c: u8) -> bool {
	return c >= '0' && c <= '9'
}

is_alpha :: proc(c: u8) -> bool {
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'
}

skip :: proc(p: ^Parser) {
	for p.pos < len(p.s) && p.s[p.pos] == ' ' {
		p.pos += 1
	}
}

parse_atom :: proc(p: ^Parser) -> i64 {
	skip(p)
	if p.pos < len(p.s) && is_digit(p.s[p.pos]) {
		v: i64 = 0
		for p.pos < len(p.s) && is_digit(p.s[p.pos]) {
			v = v * 10 + i64(p.s[p.pos] - '0')
			p.pos += 1
		}
		return v
	}
	if p.pos < len(p.s) && is_alpha(p.s[p.pos]) {
		start := p.pos
		for p.pos < len(p.s) && (is_alpha(p.s[p.pos]) || is_digit(p.s[p.pos])) {
			p.pos += 1
		}
		v, ok := p.env[p.s[start:p.pos]]
		if !ok {
			panic("unbound name")
		}
		return v
	}
	if p.pos < len(p.s) && p.s[p.pos] == '(' {
		p.pos += 1
		v := parse_power(p)
		skip(p)
		if p.pos >= len(p.s) || p.s[p.pos] != ')' {
			panic("expected )")
		}
		p.pos += 1
		return v
	}
	panic("syntax error")
}

// power := atom [ "**" power ]   (right associative)
parse_power :: proc(p: ^Parser) -> i64 {
	base := parse_atom(p)
	skip(p)
	if p.pos + 1 < len(p.s) && p.s[p.pos] == '*' && p.s[p.pos + 1] == '*' {
		p.pos += 2
		e := parse_power(p)
		r: i64 = 1
		for _ in 0 ..< e {
			r *= base
		}
		return r
	}
	return base
}

eval_in :: proc(code: string, env: map[string]i64) -> i64 {
	p := Parser{s = code, pos = 0, env = env}
	v := parse_power(&p)
	skip(&p)
	if p.pos != len(code) {
		panic("trailing input")
	}
	return v
}

eval_with_x :: proc(code: string, a, b: i64) -> i64 {
	env_a := make(map[string]i64)
	defer delete(env_a)
	env_a["x"] = a
	env_b := make(map[string]i64)
	defer delete(env_b)
	env_b["x"] = b
	return eval_in(code, env_b) - eval_in(code, env_a)
}

main :: proc() {
	fmt.println(eval_with_x("2 ** x", 3, 5))
}
