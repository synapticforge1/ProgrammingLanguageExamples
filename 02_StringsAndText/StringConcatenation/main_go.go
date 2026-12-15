// Rosetta Code: String concatenation - https://rosettacode.org/wiki/String_concatenation
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

func main() {
    // text assigned to a string variable
    s := "hello"

    // concatenate variable and literal and output the result
    fmt.Println(s + " world")

    // concatenate variable and literal, assign result to another string variable
    s2 := s + " world"

    // output second string variable
    fmt.Println(s2)
}
