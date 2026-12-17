// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

type trit int8

const (
    trFalse trit = iota - 1
    trMaybe
    trTrue
)

// String prints the result form; the operand form is padded to five columns (pad).
func (t trit) String() string {
    switch t {
    case trFalse:
        return "FALSE"
    case trMaybe:
        return "MAYBE"
    case trTrue:
        return "TRUE"
    }
    panic("Invalid trit")
}

func (t trit) pad() string {
    if t == trTrue {
        return "TRUE "
    }
    return t.String()
}

func trNot(t trit) trit {
    return -t
}

func trAnd(s, t trit) trit {
    if s < t {
        return s
    }
    return t
}

func trOr(s, t trit) trit {
    if s > t {
        return s
    }
    return t
}

func trEq(s, t trit) trit {
    return s * t
}

func trXor(s, t trit) trit {
    return trNot(trEq(s, t))
}

func main() {
    trSet := []trit{trFalse, trTrue, trMaybe}

    fmt.Println("\nTrit logical inverse, '~'")
    for _, t := range trSet {
        fmt.Printf("  ~%s = %s\n", t.pad(), trNot(t))
    }

    ops := []struct {
        name, sym string
        f         func(s, t trit) trit
    }{
        {"and", "&", trAnd},
        {"or", "|", trOr},
        {"exclusive-or", "^", trXor},
    }
    for _, op := range ops {
        fmt.Printf("\nTrit logical %s, '%s'\n", op.name, op.sym)
        for _, s := range trSet {
            for _, t := range trSet {
                fmt.Printf("  %s %s %s = %s\n", s.pad(), op.sym, t.pad(), op.f(s, t))
            }
        }
    }
}
