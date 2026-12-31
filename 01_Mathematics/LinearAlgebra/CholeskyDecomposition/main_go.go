// Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and the output format of main_py.py. See ATTRIBUTION.md. The packed symmetric and lower types and choleskyLower are the RC code; the print methods now expand them to full rows.
package main

import (
    "fmt"
    "math"
    "strings"
)

// symmetric and lower use a packed representation that stores only
// the lower triangle.

type symmetric struct {
    order int
    ele   []float64
}

type lower struct {
    order int
    ele   []float64
}

func printRows(rows [][]float64) {
    for _, r := range rows {
        parts := make([]string, len(r))
        for i, e := range r {
            parts[i] = fmt.Sprintf("%9.5f", e)
        }
        fmt.Println(strings.Join(parts, ", "))
    }
}

// symmetric.print prints a square matrix from the packed representation,
// printing the upper triange as a transpose of the lower.
func (s *symmetric) print() {
    rows := make([][]float64, s.order)
    row, diag := 1, 0
    r := 0
    for i, e := range s.ele {
        rows[r] = append(rows[r], e)
        if i == diag {
            for j, col := diag+row, row; col < s.order; j += col {
                rows[r] = append(rows[r], s.ele[j])
                col++
            }
            r++
            row++
            diag += row
        }
    }
    printRows(rows)
}

// lower.print prints a square matrix from the packed representation,
// printing the upper triangle as all zeros.
func (l *lower) print() {
    rows := make([][]float64, l.order)
    row, diag := 1, 0
    r := 0
    for i, e := range l.ele {
        rows[r] = append(rows[r], e)
        if i == diag {
            for j := row; j < l.order; j++ {
                rows[r] = append(rows[r], 0.)
            }
            r++
            row++
            diag += row
        }
    }
    printRows(rows)
}

// choleskyLower returns the cholesky decomposition of a symmetric real
// matrix.  The matrix must be positive definite but this is not checked.
func (a *symmetric) choleskyLower() *lower {
    l := &lower{a.order, make([]float64, len(a.ele))}
    row, col := 1, 1
    dr := 0 // index of diagonal element at end of row
    dc := 0 // index of diagonal element at top of column
    for i, e := range a.ele {
        if i < dr {
            d := (e - l.ele[i]) / l.ele[dc]
            l.ele[i] = d
            ci, cx := col, dc
            for j := i + 1; j <= dr; j++ {
                cx += ci
                ci++
                l.ele[j] += d * l.ele[cx]
            }
            col++
            dc += col
        } else {
            l.ele[i] = math.Sqrt(e - l.ele[i])
            row++
            dr += row
            col = 1
            dc = 0
        }
    }
    return l
}

func main() {
    demo(1, &symmetric{3, []float64{
        25,
        15, 18,
        -5, 0, 11}})
    fmt.Println()
    demo(2, &symmetric{4, []float64{
        18,
        22, 70,
        54, 86, 174,
        42, 62, 134, 106}})
}

func demo(n int, a *symmetric) {
    fmt.Printf("Test %d: \n", n)
    a.print()
    fmt.Println()
    fmt.Printf("Lower Cholesky %d: \n", n)
    a.choleskyLower().print()
}
