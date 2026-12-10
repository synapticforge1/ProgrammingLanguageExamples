// Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "os"
    "unicode"
)

const file = "rsc/unixdict.txt"

func main() {
    bs, err := os.ReadFile(file)
    if err != nil {
        fmt.Println(err)
        return
    }
    m := make(map[rune]int)
    for _, r := range string(bs) {
        m[unicode.ToLower(r)]++
    }
    // answer is now in m.  format output, letters a to z in order:
    for l := 'a'; l <= 'z'; l++ {
        fmt.Printf("%c=%d\n", l, m[l])
    }
}
