// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output format (per-token trace in main_py's format, D56). See ATTRIBUTION.md.
package main

import (
    "fmt"
    "strings"
)

var tests = []string{
    "3 4 2 * 1 5 - 2 3 ^ ^ / +",
    "1 2 + 3 4 + ^ 5 6 + ^",
}

var opa = map[string]struct {
    prec   int
    rAssoc bool
}{
    "^": {4, true},
    "*": {3, false},
    "/": {3, false},
    "+": {2, false},
    "-": {2, false},
}

const nPrec = 9

func main() {
    for i, t := range tests {
        if i > 0 {
            fmt.Println()
        }
        res := parseRPN(t)
        fmt.Println("Input: ", t)
        fmt.Println("Output:", res)
    }
}

func parseRPN(e string) string {
    type sf struct {
        prec int
        expr string
        repr string
    }
    fmt.Println("TOKEN  STACK")
    var stack []sf
    for _, tok := range strings.Fields(e) {
        if op, isOp := opa[tok]; isOp {
            rhs := &stack[len(stack)-1]
            stack = stack[:len(stack)-1]
            lhs := &stack[len(stack)-1]
            if lhs.prec < op.prec || (lhs.prec == op.prec && op.rAssoc) {
                lhs.expr = "(" + lhs.expr + ")"
            }
            lhs.repr = "Node(" + rhs.repr + ",'" + tok + "'," + lhs.repr + ")"
            lhs.expr += " " + tok + " "
            if rhs.prec < op.prec || (rhs.prec == op.prec && !op.rAssoc) {
                lhs.expr += "(" + rhs.expr + ")"
            } else {
                lhs.expr += rhs.expr
            }
            lhs.prec = op.prec
        } else {
            stack = append(stack, sf{nPrec, tok, "'" + tok + "'"})
        }
        reprs := make([]string, len(stack))
        for i, f := range stack {
            reprs[i] = f.repr
        }
        fmt.Printf("%-7s[%s]\n", tok, strings.Join(reprs, ", "))
    }
    return stack[0].expr
}
