// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "strings"
)

var input = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3"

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

// table holds the steps: token, action, RPN output, operator stack, notes.
var table = [][5]string{{"TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES"}}

func main() {
    fmt.Printf("For infix expression: '%s'\n\n", input)
    rpn := parseInfix(input)
    var widths [5]int
    for _, r := range table {
        for i, c := range r {
            if len(c) > widths[i] {
                widths[i] = len(c)
            }
        }
    }
    cells := make([]string, 5)
    for i, c := range table[0] {
        pad := widths[i] - len(c)
        cells[i] = strings.Repeat(" ", pad/2) + c + strings.Repeat(" ", pad-pad/2)
    }
    fmt.Println(strings.Join(cells, " "))
    for _, r := range table[1:] {
        for i, c := range r {
            cells[i] = c + strings.Repeat(" ", widths[i]-len(c))
        }
        fmt.Println(strings.Join(cells, " "))
    }
    fmt.Printf("\n The final output RPN is: '%s'\n", rpn)
}

func parseInfix(e string) (rpn string) {
    var stack []string // holds operators and left parenthesis
    add := func(v, action, note string) {
        table = append(table, [5]string{v, action, rpn, strings.Join(stack, " "), note})
    }
    for _, tok := range strings.Fields(e) {
        switch tok {
        case "(":
            stack = append(stack, tok) // push "(" to stack
            add(tok, "Push op token to stack", "")
        case ")":
            v, note := tok, "Pop ops from stack to output"
            var op string
            for {
                // pop item ("(" or operator) from stack
                op, stack = stack[len(stack)-1], stack[:len(stack)-1]
                if op == "(" {
                    add(v, "(Pop & discard \"(\")", note)
                    break // discard "("
                }
                rpn += " " + op // add operator to result
                add(v, "(Pop op)", note)
                v, note = "", ""
            }
            add(v, "Discard \")\"", "")
        default:
            if o1, isOp := opa[tok]; isOp {
                // token is an operator
                v, note := tok, "Pop ops from stack to output"
                for len(stack) > 0 {
                    // consider top item on stack
                    op := stack[len(stack)-1]
                    if o2, isOp := opa[op]; !isOp || o1.prec > o2.prec ||
                        o1.prec == o2.prec && o1.rAssoc {
                        break
                    }
                    // top item is an operator that needs to come off
                    stack = stack[:len(stack)-1] // pop it
                    rpn += " " + op              // add it to result
                    add(v, "(Pop op)", note)
                    v, note = "", ""
                }
                // push operator (the new one) to stack
                stack = append(stack, tok)
                add(v, "Push op token to stack", "")
            } else { // token is an operand
                if rpn > "" {
                    rpn += " "
                }
                rpn += tok // add operand to result
                add(tok, "Add number to output", "")
            }
        }
    }
    // drain stack to result
    note := "Drain stack to output"
    for len(stack) > 0 {
        rpn += " " + stack[len(stack)-1]
        stack = stack[:len(stack)-1]
        add("", "(Pop op)", note)
        note = ""
    }
    return
}
