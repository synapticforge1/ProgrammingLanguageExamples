// Rosetta Code: Sudan function - https://rosettacode.org/wiki/Sudan_function
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

func F(n, x, y int) int {
    if n == 0 {
        return x + y
    }
    if y == 0 {
        return x
    }
    return F(n-1, F(n, x, y-1), F(n, x, y-1)+y)
}

func main() {
    fmt.Printf("F(1,3,3) =  %d\n", F(1, 3, 3))
}
