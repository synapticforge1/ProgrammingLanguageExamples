// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "errors"
    "fmt"
    "math"
    "regexp"
    "strconv"
    "strings"
)

func main() {
    for _, line := range []string{
        "0 0 1 1",
        " 0 1 19 20",
        " 0 999 4000 4999 7000 7999",
        "1 2 3 4 5 6 7 8 7 6 5 4 3 2 1",
        "1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 ",
    } {
        fmt.Println("\nNumbers:", line)
        s, _, min, max, err := spark(strings.TrimSpace(line))
        if err != nil {
            fmt.Println(err)
            return
        }
        fmt.Printf("  min: %f; max: %f\n", min, max)
        fmt.Println("  " + s)
    }
}

var sep = regexp.MustCompile(`[\s,]+`)

func spark(s0 string) (sp string, n int, min, max float64, err error) {
    ss := sep.Split(s0, -1)
    n = len(ss)
    vs := make([]float64, n)
    var v float64
    min = math.Inf(1)
    max = math.Inf(-1)
    for i, s := range ss {
        switch v, err = strconv.ParseFloat(s, 64); {
        case err != nil:
        case math.IsNaN(v):
            err = errors.New("NaN not supported.")
        case math.IsInf(v, 0):
            err = errors.New("Inf not supported.")
        default:
            if v < min {
                min = v
            }
            if v > max {
                max = v
            }
            vs[i] = v
            continue
        }
        return
    }
    if min == max {
        sp = strings.Repeat("▄", n)
    } else {
        rs := make([]rune, n)
        f := 8 / (max - min)
        for j, v := range vs {
            i := rune(f * (v - min))
            if i > 7 {
                i = 7
            }
            rs[j] = '▁' + i
        }
        sp = string(rs)
    }
    return
}
