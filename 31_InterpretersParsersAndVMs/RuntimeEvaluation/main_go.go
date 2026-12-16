// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Transliterated from main_py.py (the Rosetta Code Go solution needs the third-party go-eval package and is not used). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Go has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55).
package main

import (
	"fmt"
	"os"
)

type evaluator struct {
	s    string
	pos  int
	a, b int
}

func (e *evaluator) fail(msg string) {
	fmt.Fprintln(os.Stderr, "eval error:", msg)
	os.Exit(1)
}

func (e *evaluator) peek() byte {
	for e.pos < len(e.s) && e.s[e.pos] == ' ' {
		e.pos++
	}
	if e.pos < len(e.s) {
		return e.s[e.pos]
	}
	return 0
}

func isDigit(c byte) bool { return c >= '0' && c <= '9' }
func isAlpha(c byte) bool { return c >= 'a' && c <= 'z' }

func (e *evaluator) unary() int {
	c := e.peek()
	switch {
	case c == '-':
		e.pos++
		return -e.unary()
	case isDigit(c):
		n := 0
		for e.pos < len(e.s) && isDigit(e.s[e.pos]) {
			n = n*10 + int(e.s[e.pos]-'0')
			e.pos++
		}
		return n
	case isAlpha(c):
		start := e.pos
		for e.pos < len(e.s) && isAlpha(e.s[e.pos]) {
			e.pos++
		}
		switch name := e.s[start:e.pos]; name {
		case "abs":
			if e.peek() != '(' {
				e.fail("expected (")
			}
			e.pos++
			v := e.expr()
			if e.peek() != ')' {
				e.fail("expected )")
			}
			e.pos++
			if v < 0 {
				return -v
			}
			return v
		case "a":
			return e.a
		case "b":
			return e.b
		default:
			e.fail("unknown name " + name)
		}
	}
	e.fail("unexpected character")
	return 0
}

func (e *evaluator) expr() int {
	v := e.unary()
	for e.peek() == '*' {
		e.pos++
		v *= e.unary()
	}
	return v
}

func eval(src string, a, b int) int {
	e := &evaluator{s: src, a: a, b: b}
	v := e.expr()
	if e.peek() != 0 {
		e.fail("trailing input")
	}
	return v
}

func main() {
	a, b := -5, 7
	fmt.Println(eval("abs(a * b)", a, b))
}
