// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (the Rosetta Code Go solution needs the unmaintained go-eval package). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Go has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
package main

import (
	"fmt"
	"strings"
)

type parser struct {
	s   string
	pos int
	env map[string]int64
}

func (p *parser) skip() {
	for p.pos < len(p.s) && p.s[p.pos] == ' ' {
		p.pos++
	}
}

func isDigit(c byte) bool { return c >= '0' && c <= '9' }
func isAlpha(c byte) bool { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_' }

func (p *parser) parseAtom() int64 {
	p.skip()
	if p.pos < len(p.s) && isDigit(p.s[p.pos]) {
		var v int64
		for p.pos < len(p.s) && isDigit(p.s[p.pos]) {
			v = v*10 + int64(p.s[p.pos]-'0')
			p.pos++
		}
		return v
	}
	if p.pos < len(p.s) && isAlpha(p.s[p.pos]) {
		start := p.pos
		for p.pos < len(p.s) && (isAlpha(p.s[p.pos]) || isDigit(p.s[p.pos])) {
			p.pos++
		}
		v, ok := p.env[p.s[start:p.pos]]
		if !ok {
			panic("unbound name")
		}
		return v
	}
	if p.pos < len(p.s) && p.s[p.pos] == '(' {
		p.pos++
		v := p.parsePower()
		p.skip()
		if p.pos >= len(p.s) || p.s[p.pos] != ')' {
			panic("expected )")
		}
		p.pos++
		return v
	}
	panic("syntax error")
}

// power := atom [ "**" power ]   (right associative)
func (p *parser) parsePower() int64 {
	base := p.parseAtom()
	p.skip()
	if strings.HasPrefix(p.s[p.pos:], "**") {
		p.pos += 2
		e := p.parsePower()
		var r int64 = 1
		for i := int64(0); i < e; i++ {
			r *= base
		}
		return r
	}
	return base
}

func evalIn(code string, env map[string]int64) int64 {
	p := &parser{s: code, env: env}
	v := p.parsePower()
	p.skip()
	if p.pos != len(p.s) {
		panic("trailing input")
	}
	return v
}

func evalWithX(code string, a, b int64) int64 {
	return evalIn(code, map[string]int64{"x": b}) - evalIn(code, map[string]int64{"x": a})
}

func main() {
	fmt.Println(evalWithX("2 ** x", 3, 5))
}
