// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from the first argument when given, otherwise rsc/input.txt; bool results replace C's longjmp.
import os

struct Parser {
	src string // the statement being checked
mut:
	pos int // current position in it
}

fn (p &Parser) ch(i int) u8 {
	return if i < p.src.len { p.src[i] } else { u8(0) }
}

fn is_space(c u8) bool {
	return c == ` ` || (c >= 9 && c <= 13)
}

fn is_digit(c u8) bool {
	return c >= `0` && c <= `9`
}

fn is_alpha(c u8) bool {
	return (c >= `a` && c <= `z`) || (c >= `A` && c <= `Z`)
}

fn is_alnum(c u8) bool {
	return is_digit(c) || is_alpha(c)
}

fn (mut p Parser) at(c u8) bool {
	if p.ch(p.pos) == c {
		p.pos++
		return true
	}
	return false
}

fn (p &Parser) test(s string) bool {
	return p.src.len - p.pos >= s.len && p.src[p.pos..p.pos + s.len] == s
		&& !is_alnum(p.ch(p.pos + s.len)) && p.ch(p.pos + s.len) != `_`
}

fn (mut p Parser) is_word(s string) bool {
	if p.test(s) {
		p.pos += s.len
		return true
	}
	return false
}

// fail prints the error report and returns false so the callers can stop.
fn (p &Parser) fail(message string) bool {
	print('false  ${p.src}\n${' '.repeat(p.pos + 7)}^ ${message}\n')
	return false
}

fn (mut p Parser) skip_space() {
	for is_space(p.ch(p.pos)) {
		p.pos++
	}
}

fn (mut p Parser) expr(level int) bool {
	p.skip_space()
	if p.at(`(`) {
		if !p.expr(0) {
			return false
		}
		if !p.at(`)`) {
			return p.fail('missing close paren')
		}
	} else if level <= 4 && p.is_word('not') {
		if !p.expr(6) {
			return false
		}
	} else if p.test('or') || p.test('and') || p.test('not') {
		return p.fail('expected a primary, found an operator')
	} else if is_digit(p.ch(p.pos)) {
		for is_digit(p.ch(p.pos)) {
			p.pos++
		}
	} else if is_alpha(p.ch(p.pos)) {
		for is_alnum(p.ch(p.pos)) || p.ch(p.pos) == `_` {
			p.pos++
		}
	} else {
		return p.fail('expected a primary')
	}

	for { // then look for zero or more valid following operators
		p.skip_space()
		if level <= 2 && p.is_word('or') {
			if !p.expr(3) {
				return false
			}
		} else if level <= 3 && p.is_word('and') {
			if !p.expr(4) {
				return false
			}
		} else if level <= 4 && (p.at(`=`) || p.at(`<`)) {
			if !p.expr(5) {
				return false
			}
		} else if level == 5 && (p.ch(p.pos) == `=` || p.ch(p.pos) == `<`) {
			return p.fail('non-associative')
		} else if level <= 6 && (p.at(`+`) || p.at(`-`)) {
			if !p.expr(7) {
				return false
			}
		} else if level <= 7 && (p.at(`*`) || p.at(`/`)) {
			if !p.expr(8) {
				return false
			}
		} else {
			break
		}
	}
	return true
}

fn parse(source string) {
	mut p := Parser{
		src: source
	}
	if !p.expr(0) {
		return
	}
	if p.pos < p.src.len {
		p.fail('unexpected character following valid parse')
		return
	}
	print(' true  ${source}\n')
}

fn main() {
	path := if os.args.len > 1 { os.args[1] } else { 'rsc/input.txt' }
	text := os.read_file(path) or {
		eprintln('cannot read ${path}')
		exit(1)
	}
	for raw in text.split('\n') {
		line := raw.trim_right('\r')
		if line.len > 0 {
			parse(line)
		}
	}
}
