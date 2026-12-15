// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "strings"
)

func main() {
    s := "abcdefgh"
    n, m := 2, 3
    // starting from n characters in and of m length
    fmt.Println(s[n-1 : n-1+m])
    // starting from n characters in, up to the end of the string
    fmt.Println(s[n-1:])
    // whole string minus last character
    fmt.Println(s[:len(s)-1])
    // starting from a known character within the string and of m length
    dx := strings.IndexByte(s, 'd')
    fmt.Println(s[dx : dx+m])
    // starting from a known substring within the string and of m length
    sx := strings.Index(s, "cd")
    fmt.Println(s[sx : sx+m])
}
