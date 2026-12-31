// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (the Rosetta Code Go solution checks with go/parser and prints a different result format, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from os.Args[1] when given, otherwise rsc/input.txt; bool results replace C's longjmp.
package main

import (
	"fmt"
	"os"
	"strings"
)

var src string // the statement being checked
var pos int    // current position in it

func ch(i int) byte {
	if i < len(src) {
		return src[i]
	}
	return 0
}

func isSpace(c byte) bool { return c == ' ' || (c >= 9 && c <= 13) }
func isDigit(c byte) bool { return c >= '0' && c <= '9' }
func isAlpha(c byte) bool { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') }
func isAlnum(c byte) bool { return isDigit(c) || isAlpha(c) }

func at(c byte) bool {
	if ch(pos) == c {
		pos++
		return true
	}
	return false
}

func test(s string) bool {
	return strings.HasPrefix(src[pos:], s) && !isAlnum(ch(pos+len(s))) && ch(pos+len(s)) != '_'
}

func is(s string) bool {
	if test(s) {
		pos += len(s)
		return true
	}
	return false
}

// fail prints the error report and returns false so the callers can stop.
func fail(message string) bool {
	fmt.Printf("false  %s\n%s^ %s\n", src, strings.Repeat(" ", pos+7), message)
	return false
}

func skipSpace() {
	for isSpace(ch(pos)) {
		pos++
	}
}

func expr(level int) bool {
	skipSpace()
	if at('(') {
		if !expr(0) {
			return false
		}
		if !at(')') {
			return fail("missing close paren")
		}
	} else if level <= 4 && is("not") {
		if !expr(6) {
			return false
		}
	} else if test("or") || test("and") || test("not") {
		return fail("expected a primary, found an operator")
	} else if isDigit(ch(pos)) {
		for isDigit(ch(pos)) {
			pos++
		}
	} else if isAlpha(ch(pos)) {
		for isAlnum(ch(pos)) || ch(pos) == '_' {
			pos++
		}
	} else {
		return fail("expected a primary")
	}

	for { // then look for zero or more valid following operators
		skipSpace()
		if level <= 2 && is("or") {
			if !expr(3) {
				return false
			}
		} else if level <= 3 && is("and") {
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

func parse(source string) {
	src = source
	pos = 0
	if !expr(0) {
		return
	}
	if pos < len(src) {
		fail("unexpected character following valid parse")
		return
	}
	fmt.Printf(" true  %s\n", src)
}

func main() {
	path := "rsc/input.txt"
	if len(os.Args) > 1 {
		path = os.Args[1]
	}
	data, err := os.ReadFile(path)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	for _, line := range strings.Split(string(data), "\n") {
		line = strings.TrimRight(line, "\r")
		if line != "" {
			parse(line)
		}
	}
}
