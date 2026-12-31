// Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output format (one "[a, b, c, d]" line per row with %.1f like main_py.py, no input print, rows divided by the pivot like main_py.py). See ATTRIBUTION.md.
package main

import (
    "fmt"
    "strings"
)

type matrix [][]float64

func (m matrix) print() {
    for _, r := range m {
        parts := make([]string, len(r))
        for i, v := range r {
            parts[i] = fmt.Sprintf("%.1f", v)
        }
        fmt.Println("[" + strings.Join(parts, ", ") + "]")
    }
}

func main() {
    m := matrix{
        { 1, 2, -1,  -4},
        { 2, 3, -1, -11},
        {-2, 0, -3,  22},
    }
    rref(m)
    m.print()
}

func rref(m matrix) {
    lead := 0
    rowCount := len(m)
    columnCount := len(m[0])
    for r := 0; r < rowCount; r++ {
        if lead >= columnCount {
            return
        }
        i := r
        for m[i][lead] == 0 {
            i++
            if rowCount == i {
                i = r
                lead++
                if columnCount == lead {
                    return
                }
            }
        }
        m[i], m[r] = m[r], m[i]
        f := m[r][lead]
        for j, _ := range m[r] {
            m[r][j] /= f
        }
        for i = 0; i < rowCount; i++ {
            if i != r {
                f = m[i][lead]
                for j, e := range m[r] {
                    m[i][j] -= e * f
                }
            }
        }
        lead++
    }
}
