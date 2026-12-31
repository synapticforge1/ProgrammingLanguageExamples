// Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

func main() {
    sum, prod := 0, 1
    for _, x := range []int{1,2,3,4} {
        sum += x
        prod *= x
    }
    fmt.Println(sum)
    fmt.Println(prod)
}
