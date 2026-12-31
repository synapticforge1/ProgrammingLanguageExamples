// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output format. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "math/big"
    "strconv"
    "strings"
)

var suffixes = " KMGTPEZYXWVU"
var ggl = googol()

func googol() *big.Float {
    g1 := new(big.Float).SetPrec(500)
    g1.SetInt64(10000000000)
    g := new(big.Float)
    g.Set(g1)
    for i := 2; i <= 10; i++ {
        g.Mul(g, g1)
    }
    return g
}

func suffize(arg string) {
    fields := strings.Fields(arg)
    a := fields[0]
    if a == "" {
        a = "0"
    }
    var places, base int
    var label string
    switch len(fields) {
    case 1:
        places = -1
        base = 10
        label = fields[0]
    case 2:
        places, _ = strconv.Atoi(fields[1])
        base = 10
        label = fields[0] + " " + fields[1]
    case 3:
        if fields[1] == "," {
            places = -1
            label = fields[0] + " None " + fields[2]
        } else {
            places, _ = strconv.Atoi(fields[1])
            label = fields[0] + " " + fields[1] + " " + fields[2]
        }
        base, _ = strconv.Atoi(fields[2])
        if base != 2 && base != 10 {
            base = 10
        }
    }
    a = strings.Replace(a, ",", "", -1) // get rid of any commas
    sign := ""
    if a[0] == '+' || a[0] == '-' {
        sign = string(a[0])
        a = a[1:] // remove any sign after storing it
    }
    b := new(big.Float).SetPrec(500)
    d := new(big.Float).SetPrec(500)
    b.SetString(a)
    g := false
    if b.Cmp(ggl) >= 0 {
        g = true
    }
    if !g && base == 2 {
        d.SetUint64(1024)
    } else if !g && base == 10 {
        d.SetUint64(1000)
    } else {
        d.Set(ggl)
    }
    c := 0
    for b.Cmp(d) >= 0 && c < 12 { // allow b >= 1K if c would otherwise exceed 12
        b.Quo(b, d)
        c++
    }
    var suffix string
    if !g {
        suffix = string(suffixes[c])
    } else {
        suffix = "googol"
    }
    if base == 2 {
        suffix += "i"
    }
    var num string
    if places >= 0 {
        num = fmt.Sprintf("%.*f", places, b)
    } else {
        // no digits given: three decimals, trailing zeros dropped (as main_py)
        num = strings.TrimRight(strings.TrimRight(fmt.Sprintf("%.3f", b), "0"), ".")
    }
    fmt.Printf("%s : %s%s%s\n", label, sign, num, suffix)
}

func main() {
    tests := []string{
        "87,654,321",
        "-998,877,665,544,332,211,000      3",
        "+112,233                          0",
        "16,777,216                        1",
        "456,789,100,000,000               2",
        "456,789,100,000,000               2      10",
        "456,789,100,000,000               5       2",
        "456,789,100,000.000e+00           0      10",
        "+16777216                         ,       2",
        "1.2e101",
    }
    for _, test := range tests {
        suffize(test)
    }
}
