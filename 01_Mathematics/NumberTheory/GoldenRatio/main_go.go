// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output format (phi and the error printed with %.14g, 14 significant digits, D74). See ATTRIBUTION.md.
package main

import (
    "fmt"
    "math"
)

func main() {
    oldPhi := 1.0
    var phi float64
    iters := 0
    limit := 1e-5
    for {
        phi = 1.0 + 1.0/oldPhi
        iters++
        if math.Abs(phi-oldPhi) <= limit {
            break
        }
        oldPhi = phi
    }
    fmt.Printf("Final value of phi : %.14g\n", phi)
    actualPhi := (1.0 + math.Sqrt(5.0)) / 2.0
    fmt.Printf("Number of iterations : %d\n", iters)
    fmt.Printf("Error (approx) : %.14g\n", phi-actualPhi)
}
