// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
// A stateful function (a closure) that takes one number at a time, with Welford's formula.
package main

import (
    "fmt"
    "math"
    "strings"
)

func newRsdv() func(float64) float64 {
    var n, a, q  float64
    return func(x float64) float64 {
        n++
        a1 := a+(x-a)/n
        q, a = q+(x-a)*(x-a1), a1
        return math.Sqrt(q/n)
    }
}

// 14 significant digits (D74), plus ".0" on a whole number, like Python's repr
func f14(x float64) string {
    s := fmt.Sprintf("%.14g", x)
    if !strings.ContainsAny(s, ".e") {
        s += ".0"
    }
    return s
}

func main() {
    r := newRsdv()
    for _, x := range []float64{2,4,4,4,5,5,7,9} {
        fmt.Printf("%v, %s\n", x, f14(r(x)))
    }
}
