// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "strings"
)

type ckey struct {
    enc, dec func(rune) rune
}

func newCaesar(k int) (*ckey, bool) {
    if k < 1 || k > 25 {
        return nil, false
    }
    rk := rune(k)
    return &ckey{
        enc: func(c rune) rune {
            if c >= 'a' && c <= 'z'-rk || c >= 'A' && c <= 'Z'-rk {
                return c + rk
            } else if c > 'z'-rk && c <= 'z' || c > 'Z'-rk && c <= 'Z' {
                return c + rk - 26
            }
            return c
        },
        dec: func(c rune) rune {
            if c >= 'a'+rk && c <= 'z' || c >= 'A'+rk && c <= 'Z' {
                return c - rk
            } else if c >= 'a' && c < 'a'+rk || c >= 'A' && c < 'A'+rk {
                return c - rk + 26
            }
            return c
        },
    }, true
}

func (ck ckey) encipher(pt string) string {
    return strings.Map(ck.enc, pt)
}

func (ck ckey) decipher(ct string) string {
    return strings.Map(ck.dec, ct)
}

func main() {
    // The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
    for _, key := range []int{2, 20} {
        ck, _ := newCaesar(key)
        fmt.Println(ck.encipher("HI"))
    }

    pt := "The quick brown fox jumped over the lazy dogs"
    ck, _ := newCaesar(11)
    ct := ck.encipher(pt)
    fmt.Println(pt)
    fmt.Println(ct)
    fmt.Println(ck.decipher(ct))
}
