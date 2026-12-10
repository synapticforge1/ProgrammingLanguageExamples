// Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "strings"
)

func main() {
    comb(5, 3, func(c []int) {
        parts := make([]string, len(c))
        for i, v := range c {
            parts[i] = fmt.Sprint(v)
        }
        fmt.Println(strings.Join(parts, " "))
    })
}

func comb(n, m int, emit func([]int)) {
    s := make([]int, m)
    last := m - 1
    var rc func(int, int)
    rc = func(i, next int) {
        for j := next; j < n; j++ {
            s[i] = j
            if i == last {
                emit(s)
            } else {
                rc(i+1, j+1)
            }
        }
        return
    }
    rc(0, 0)
}
