// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output format (the computed e and math.E, each rounded to 14 significant digits with %.14g, D74). See ATTRIBUTION.md.
package main

import (
    "fmt"
    "math"
)

const epsilon = 1.0e-15

func main() {
    fact := uint64(1)
    e := 2.0
    n := uint64(2)
    for {
        e0 := e
        fact *= n
        n++
        e += 1.0 / float64(fact)
        if math.Abs(e - e0) < epsilon {
            break
        }
    }
    fmt.Printf("Computed e = %.14g\n", e)
    fmt.Printf("Real e = %.14g\n", math.E)
}
