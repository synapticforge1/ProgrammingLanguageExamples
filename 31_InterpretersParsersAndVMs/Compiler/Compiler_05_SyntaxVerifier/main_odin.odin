// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from the first argument when given, otherwise rsc/input.txt; bool results replace C's longjmp.
package main

import "core:fmt"
import "core:os"
import "core:strings"

src: string // the statement being checked
pos: int    // current position in it

ch :: proc(i: int) -> u8 {
	return i < len(src) ? src[i] : 0
}

is_space :: proc(c: u8) -> bool { return c == ' ' || (c >= 9 && c <= 13) }
is_digit :: proc(c: u8) -> bool { return c >= '0' && c <= '9' }
is_alpha :: proc(c: u8) -> bool { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') }
is_alnum :: proc(c: u8) -> bool { return is_digit(c) || is_alpha(c) }

at :: proc(c: u8) -> bool {
	if ch(pos) == c {
		pos += 1
		return true
	}
	return false
}

test :: proc(s: string) -> bool {
	return strings.has_prefix(src[pos:], s) && !is_alnum(ch(pos + len(s))) && ch(pos + len(s)) != '_'
}

is_word :: proc(s: string) -> bool {
	if test(s) {
		pos += len(s)
		return true
	}
	return false
}

// fail prints the error report and returns false so the callers can stop.
fail :: proc(message: string) -> bool {
	fmt.printf("false  %s\n", src)
	for _ in 0 ..< pos + 7 {
		fmt.print(" ")
	}
	fmt.printf("^ %s\n", message)
	return false
}

skip_space :: proc() {
	for is_space(ch(pos)) {
		pos += 1
	}
}

expr :: proc(level: int) -> bool {
	skip_space()
	if at('(') {
		if !expr(0) {
			return false
		}
		if !at(')') {
			return fail("missing close paren")
		}
	} else if level <= 4 && is_word("not") {
		if !expr(6) {
			return false
		}
	} else if test("or") || test("and") || test("not") {
		return fail("expected a primary, found an operator")
	} else if is_digit(ch(pos)) {
		for is_digit(ch(pos)) {
			pos += 1
		}
	} else if is_alpha(ch(pos)) {
		for is_alnum(ch(pos)) || ch(pos) == '_' {
			pos += 1
		}
	} else {
		return fail("expected a primary")
	}

	for { // then look for zero or more valid following operators
		skip_space()
		if level <= 2 && is_word("or") {
			if !expr(3) {
				return false
			}
		} else if level <= 3 && is_word("and") {
			if !expr(4) {
				return false
			}
		} else if level <= 4 && (at('=') || at('<')) {
			if !expr(5) {
				return false
			}
		} else if level == 5 && (ch(pos) == '=' || ch(pos) == '<') {
			return fail("non-associative")
		} else if level <= 6 && (at('+') || at('-')) {
			if !expr(7) {
				return false
			}
		} else if level <= 7 && (at('*') || at('/')) {
			if !expr(8) {
				return false
			}
		} else {
			break
		}
	}
	return true
}

parse :: proc(source: string) {
	src = source
	pos = 0
	if !expr(0) {
		return
	}
	if pos < len(src) {
		fail("unexpected character following valid parse")
		return
	}
	fmt.printf(" true  %s\n", src)
}

main :: proc() {
	path := len(os.args) > 1 ? os.args[1] : "rsc/input.txt"
	data, err := os.read_entire_file_from_path(path, context.allocator)
	if err != nil {
		fmt.eprintln("cannot read", path)
		os.exit(1)
	}
	text := string(data)
	for raw in strings.split_lines_iterator(&text) {
		line := strings.trim_right(raw, "\r")
		if len(line) > 0 {
			parse(line)
		}
	}
}
