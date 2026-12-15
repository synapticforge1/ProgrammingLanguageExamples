// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "strings"
    "unicode"
)

var simple = " \t \r \n String with spaces  \t  \r  \n  "

func main() {
    show(simple)
    show(strings.TrimLeftFunc(simple, unicode.IsSpace))
    show(strings.TrimRightFunc(simple, unicode.IsSpace))
    // equivalent to strings.TrimFunc(simple, unicode.IsSpace)
    show(strings.TrimSpace(simple))
}

func show(str string) {
    r := strings.NewReplacer("\t", "\\t", "\r", "\\r", "\n", "\\n")
    fmt.Printf("'%s'\n", r.Replace(str))
}
