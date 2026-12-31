// Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py: {} brackets, ", " separators, ".0" on whole numbers). See ATTRIBUTION.md.
package main

import (
    "fmt"
    "log"
    "strconv"
    "strings"
)

// shortest round-trip digits with ".0" on a whole number (like Python's repr)
func fmtf(x float64) string {
    s := strconv.FormatFloat(x, 'f', -1, 64)
    if !strings.Contains(s, ".") {
        s += ".0"
    }
    return s
}

func fmtVec(v []float64) string {
    parts := make([]string, len(v))
    for i, x := range v {
        parts[i] = fmtf(x)
    }
    return "{" + strings.Join(parts, ", ") + "}"
}

func centroid(pts [][]float64) []float64 {
    n := len(pts)
    if n == 0 {
        log.Fatal("Slice must contain at least one point.")
    }
    d := len(pts[0])
    for i := 1; i < n; i++ {
        if len(pts[i]) != d {
            log.Fatal("Points must all have the same dimension.")
        }
    }
    res := make([]float64, d)
    for j := 0; j < d; j++ {
        for i := 0; i < n; i++ {
            res[j] += pts[i][j]
        }
        res[j] /= float64(n)
    }
    return res
}

func main() {
    points := [][][]float64{
        {{1}, {2}, {3}},
        {{8, 2}, {0, 0}},
        {{5, 5, 0}, {10, 10, 0}},
        {{1, 3.1, 6.5}, {-2, -5, 3.4}, {-7, -4, 9}, {2, 0, 3}},
        {{0, 0, 0, 0, 1}, {0, 0, 0, 1, 0}, {0, 0, 1, 0, 0}, {0, 1, 0, 0, 0}},
    }
    for _, pts := range points {
        parts := make([]string, len(pts))
        for i, p := range pts {
            parts[i] = fmtVec(p)
        }
        fmt.Println("{"+strings.Join(parts, ", ")+"}", "=> Centroid:", fmtVec(centroid(pts)))
    }
}
