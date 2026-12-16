// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The stack is printed as main_py does: a list of floats in Python's repr (shortest text, ".0" on whole numbers).
package main

import (
    "fmt"
    "math"
    "strconv"
    "strings"
)

var input = "3 4 2 * 1 5 - 2 3 ^ ^ / +"

func repr(f float64) string {
    s := strconv.FormatFloat(f, 'f', -1, 64)
    if !strings.Contains(s, ".") {
        s += ".0"
    }
    return s
}

func main() {
    var stack []float64
    for _, tok := range strings.Fields(input) {
        switch tok {
        case "+":
            stack[len(stack)-2] += stack[len(stack)-1]
            stack = stack[:len(stack)-1]
        case "-":
            stack[len(stack)-2] -= stack[len(stack)-1]
            stack = stack[:len(stack)-1]
        case "*":
            stack[len(stack)-2] *= stack[len(stack)-1]
            stack = stack[:len(stack)-1]
        case "/":
            stack[len(stack)-2] /= stack[len(stack)-1]
            stack = stack[:len(stack)-1]
        case "^":
            stack[len(stack)-2] =
                math.Pow(stack[len(stack)-2], stack[len(stack)-1])
            stack = stack[:len(stack)-1]
        default:
            f, _ := strconv.ParseFloat(tok, 64)
            stack = append(stack, f)
        }
        items := make([]string, len(stack))
        for i, v := range stack {
            items[i] = repr(v)
        }
        fmt.Printf("%s [%s]\n", tok, strings.Join(items, ", "))
    }
}
