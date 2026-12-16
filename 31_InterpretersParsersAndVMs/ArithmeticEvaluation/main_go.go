// Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
// Transliterated from main_py.py (Rosetta Code has no Go solution; the ^ operator is left out). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"math"
	"strconv"
	"strings"
)

type Node struct {
	op          byte // 'n' for a number leaf
	value       float64
	left, right *Node
}

func (n *Node) eval() float64 {
	if n.op == 'n' {
		return n.value
	}
	a, b := n.left.eval(), n.right.eval()
	switch n.op {
	case '+':
		return a + b
	case '-':
		return a - b
	case '*':
		return a * b
	}
	return a / b
}

// precedence used when comparing with the operator on the stack (index 1 of main_py's tuple)
func stackPrec(op byte) int {
	switch op {
	case '(':
		return 0
	case '+', '-':
		return 2
	}
	return 3
}

// precedence an arriving operator reduces against (index 2 of main_py's tuple)
func arrivePrec(op byte) int {
	switch op {
	case '(':
		return 8
	case '+', '-':
		return 2
	}
	return 3
}

type Yaccer struct {
	operstak    []byte
	nodestak    []*Node
	expectValue bool // state1 (a value or open paren) versus state2 (an operator or close paren)
}

func (y *Yaccer) v(valStrg string) {
	if !y.expectValue {
		y.syntaxErr(valStrg)
		return
	}
	f, _ := strconv.ParseFloat(valStrg, 64)
	y.nodestak = append(y.nodestak, &Node{op: 'n', value: f})
	y.expectValue = false
}

func (y *Yaccer) o(operchar byte) {
	if y.expectValue {
		y.syntaxErr(string(operchar))
		return
	}
	y.redeuce(arrivePrec(operchar))
	y.operstak = append(y.operstak, operchar)
	y.expectValue = true
}

func (y *Yaccer) po(operchar byte) {
	if !y.expectValue {
		y.syntaxErr(string(operchar))
		return
	}
	y.redeuce(arrivePrec(operchar))
	y.operstak = append(y.operstak, operchar)
	y.expectValue = true
}

func (y *Yaccer) syntaxErr(char string) {
	fmt.Printf("parse error - near operator \"%s\"\n", char)
}

func (y *Yaccer) pc(operchar byte) {
	if y.expectValue {
		y.syntaxErr(string(operchar))
		return
	}
	y.redeuce(1)
	if len(y.operstak) > 0 {
		y.operstak = y.operstak[:len(y.operstak)-1] // pop off open parenthesis
	} else {
		fmt.Println("Error - no open parenthesis matches close parens.")
	}
	y.expectValue = false
}

func (y *Yaccer) end() *Node {
	y.redeuce(0)
	n := y.nodestak[len(y.nodestak)-1]
	y.nodestak = y.nodestak[:len(y.nodestak)-1]
	return n
}

func (y *Yaccer) redeuce(precidence int) {
	for len(y.operstak) > 0 {
		tailOper := y.operstak[len(y.operstak)-1]
		if stackPrec(tailOper) < precidence {
			break
		}
		y.operstak = y.operstak[:len(y.operstak)-1]
		vrgt := y.nodestak[len(y.nodestak)-1]
		vlft := y.nodestak[len(y.nodestak)-2]
		y.nodestak = y.nodestak[:len(y.nodestak)-2]
		y.nodestak = append(y.nodestak, &Node{op: tailOper, left: vlft, right: vrgt})
	}
}

func lex(exprssn string, p *Yaccer) *Node {
	bgn := -1
	cp := -1
	for i := 0; i < len(exprssn); i++ {
		c := exprssn[i]
		cp++
		if strings.IndexByte("+-/*()", c) >= 0 {
			if bgn >= 0 {
				p.v(exprssn[bgn:cp])
				bgn = -1
			}
			if c == '(' {
				p.po(c)
			} else if c == ')' {
				p.pc(c)
			} else {
				p.o(c)
			}
		} else if c == ' ' || c == '\t' {
			if bgn >= 0 {
				p.v(exprssn[bgn:cp])
				bgn = -1
			}
		} else if c >= '0' && c <= '9' {
			if bgn < 0 {
				bgn = cp
			}
		} else {
			fmt.Println("Invalid character in expression")
			if bgn >= 0 {
				p.v(exprssn[bgn:cp])
				bgn = -1
			}
		}
	}
	if bgn >= 0 {
		p.v(exprssn[bgn : cp+1])
		bgn = -1
	}
	return p.end()
}

func fmtNum(x float64) string {
	if x == math.Floor(x) {
		return strconv.FormatInt(int64(x), 10)
	}
	return strconv.FormatFloat(x, 'g', -1, 64)
}

func main() {
	expr := "(1+3)*7"
	astTree := lex(expr, &Yaccer{expectValue: true})
	fmt.Println(expr, "=", fmtNum(astTree.eval()))
}
