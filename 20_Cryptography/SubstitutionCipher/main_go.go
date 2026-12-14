// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "strings"
)

const printable = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c"

var key = minstdShuffle(printable)

// shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
func minstdShuffle(s string) string {
    bs := []byte(s)
    state := uint64(1)
    for i := len(bs) - 1; i > 0; i-- {
        state = state * 48271 % 2147483647
        j := int(state % uint64(i+1))
        bs[i], bs[j] = bs[j], bs[i]
    }
    return string(bs)
}

func encode(s string) string {
    bs := []byte(s)
    for i := 0; i < len(bs); i++ {
        bs[i] = key[strings.IndexByte(printable, bs[i])]
    }
    return string(bs)
}

func decode(s string) string {
    bs := []byte(s)
    for i := 0; i < len(bs); i++ {
        bs[i] = printable[strings.IndexByte(key, bs[i])]
    }
    return string(bs)
}

func main() {
    original := "A simple example."
    encoded := encode(original)
    decoded := decode(encoded)
    fmt.Printf("The original is: %s\n", original)
    fmt.Printf("Encoding it with the key: %s\n", key)
    fmt.Printf("Gives: %s\n", encoded)
    fmt.Printf("Decoding it by the same key gives: %s\n", decoded)
}
