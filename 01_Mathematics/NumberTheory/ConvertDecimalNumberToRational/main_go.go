// Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC code (big.Rat SetString on a decimal string) is kept; the float loop first writes each float64 as its shortest decimal string.
package main

import (
    "fmt"
    "math/big"
    "strconv"
)

func main() {
    for _, f := range []float64{0.9054054, 0.518518, 0.75} {
        d := strconv.FormatFloat(f, 'f', -1, 64)
        if r, ok := new(big.Rat).SetString(d); ok {
            fmt.Println(d, r)
        } else {
            fmt.Println(d, "invalid decimal number")
        }
    }
    for _, d := range []string{"0.9054054", "0.518518", "0.75"} {
        if r, ok := new(big.Rat).SetString(d); ok {
            fmt.Println(d, r)
        } else {
            fmt.Println(d, "invalid decimal number")
        }
    }
}
