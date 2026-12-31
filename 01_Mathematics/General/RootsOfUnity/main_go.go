// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output format (the list of main_py.py, each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
package main

import (
    "fmt"
    "math"
    "math/cmplx"
    "strconv"
    "strings"
)

// 14 significant digits (an exact tie goes to the even digit), shortest form, ".0" on whole numbers
func f14(x float64) string {
    v, _ := strconv.ParseFloat(strconv.FormatFloat(x, 'e', 13, 64), 64)
    s := strconv.FormatFloat(v, 'f', -1, 64)
    if !strings.Contains(s, ".") {
        s += ".0"
    }
    return s
}

func main() {
    for n := 1; n <= 5; n++ {
        out := []string{}
        for k, r := range roots(n) {
            re, im := real(r), imag(r)
            if math.Abs(re) < 1e-6 {
                re = 0
            }
            if math.Abs(im) < 1e-6 {
                im = 0
            }
            switch {
            case k == 0:
                out = append(out, "1")
            case im == 0:
                out = append(out, f14(re))
            case re == 0:
                out = append(out, f14(im)+"i")
            default:
                out = append(out, f14(re)+" + "+f14(im)+"i")
            }
        }
        fmt.Println("[" + strings.Join(out, ", ") + "]")
    }
}

func roots(n int) []complex128 {
    r := make([]complex128, n)
    for i := 0; i < n; i++ {
        r[i] = cmplx.Rect(1, 2*math.Pi*float64(i)/float64(n))
    }
    return r
}
