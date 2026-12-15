// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "strings"
)

// ms returns the text pieces as 'x' and the separators as (index, position).
func ms(txt string, sep []string) (ans []string) {
    offset := 0
    for txt > "" {
        sepMatch := ""
        sepIndex := -1
        posMatch := len(txt)
        for j, s := range sep {
            if p := strings.Index(txt, s); p >= 0 && p < posMatch {
                sepMatch = s
                sepIndex = j
                posMatch = p
            }
        }
        if posMatch > 0 {
            ans = append(ans, fmt.Sprintf("'%s'", txt[:posMatch]))
        }
        if sepIndex >= 0 {
            ans = append(ans, fmt.Sprintf("(%d, %d)", sepIndex, offset+posMatch))
        }
        txt = txt[posMatch+len(sepMatch):]
        offset += posMatch + len(sepMatch)
    }
    return
}

func main() {
    fmt.Println("[" + strings.Join(ms("a!===b=!=c", []string{"==", "!=", "="}), ", ") + "]")
    fmt.Println("[" + strings.Join(ms("a!===b=!=c", []string{"!=", "==", "="}), ", ") + "]")
}
