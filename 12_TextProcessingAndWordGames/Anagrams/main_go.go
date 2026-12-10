// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "bytes"
    "fmt"
    "os"
    "sort"
    "strings"
)

func main() {
    b, err := os.ReadFile("rsc/unixdict.txt")
    if err != nil {
        fmt.Println(err)
        return
    }
    var ma int
    var bs byteSlice
    m := make(map[string][][]byte)
    var order []string // keys in first-seen order, so the output is deterministic
    for _, word := range bytes.Fields(b) {
        bs = append(bs[:0], byteSlice(word)...)
        sort.Sort(bs)
        k := string(bs)
        if _, ok := m[k]; !ok {
            order = append(order, k)
        }
        a := append(m[k], word)
        if len(a) > ma {
            ma = len(a)
        }
        m[k] = a
    }
    for _, k := range order {
        a := m[k]
        if len(a) == ma {
            q := make([]string, len(a))
            for i, w := range a {
                q[i] = "'" + string(w) + "'"
            }
            fmt.Printf("[%s]\n", strings.Join(q, ", "))
        }
    }
}

type byteSlice []byte

func (b byteSlice) Len() int           { return len(b) }
func (b byteSlice) Swap(i, j int)      { b[i], b[j] = b[j], b[i] }
func (b byteSlice) Less(i, j int) bool { return b[i] < b[j] }
