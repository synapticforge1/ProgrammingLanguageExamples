// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data (a space is %20, not +; "-._~" are escaped too). See ATTRIBUTION.md.
package main

import (
    "fmt"
    "net/url"
    "strings"
)

func main() {
    // QueryEscape writes a space as "+"; a literal "+" is already escaped as %2B, so this swap is safe.
    for _, s := range []string{"http://foo bar/", "Hello, World! ~-._*'()+ é€"} {
        e := strings.ReplaceAll(url.QueryEscape(s), "+", "%20")
        fmt.Println(strings.NewReplacer("-", "%2D", ".", "%2E", "_", "%5F", "~", "%7E").Replace(e))
    }
}
