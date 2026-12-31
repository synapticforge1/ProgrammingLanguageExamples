// Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py: fixed decimals, right-aligned). See ATTRIBUTION.md.
package main

import (
    "fmt"
    "strings"
)

type matrix [][]float64

func zero(n int) matrix {
    r := make([][]float64, n)
    a := make([]float64, n*n)
    for i := range r {
        r[i] = a[n*i : n*(i+1)]
    } 
    return r 
}
    
func eye(n int) matrix {
    r := zero(n)
    for i := range r {
        r[i][i] = 1
    }
    return r
}   
    
// the title, then each row as "[ a  b  c ]" with every value fixed to prec decimals and right-aligned to width
func (m matrix) print(label string, width, prec int) {
    fmt.Printf("\n%s\n", label)
    for _, r := range m {
        cells := make([]string, len(r))
        for j, e := range r {
            cells[j] = fmt.Sprintf("%*.*f", width, prec, e)
        }
        fmt.Printf("[ %s ]\n", strings.Join(cells, "  "))
    }
}

func (a matrix) pivotize() matrix { 
    p := eye(len(a))
    for j, r := range a {
        max := r[j] 
        row := j
        for i := j; i < len(a); i++ {
            if a[i][j] > max {
                max = a[i][j]
                row = i
            }
        }
        if j != row {
            // swap rows
            p[j], p[row] = p[row], p[j]
        }
    } 
    return p
}

func (m1 matrix) mul(m2 matrix) matrix {
    r := zero(len(m1))
    for i, r1 := range m1 {
        for j := range m2 {
            for k := range m1 {
                r[i][j] += r1[k] * m2[k][j]
            }
        }
    }
    return r
}

func (a matrix) lu() (l, u, p matrix) {
    l = zero(len(a))
    u = zero(len(a))
    p = a.pivotize()
    a = p.mul(a)
    for j := range a {
        l[j][j] = 1
        for i := 0; i <= j; i++ {
            sum := 0.
            for k := 0; k < i; k++ {
                sum += u[k][j] * l[i][k]
            }
            u[i][j] = a[i][j] - sum
        }
        for i := j; i < len(a); i++ {
            sum := 0.
            for k := 0; k < j; k++ {
                sum += u[k][j] * l[i][k]
            }
            l[i][j] = (a[i][j] - sum) / u[j][j]
        }
    }
    return
}

func main() {
    fmt.Println("EXAMPLE 1:-")
    showLU(matrix{
        {1, 3, 5},
        {2, 4, 7},
        {1, 1, 0}}, 1)
    fmt.Println("\nEXAMPLE 2:-")
    showLU(matrix{
        {11, 9, 24, 2},
        {1, 5, 2, 6},
        {3, 17, 18, 1},
        {2, 5, 7, 1}}, 2)
}

func showLU(a matrix, aWidth int) {
    a.print("A:", aWidth, 0)
    l, u, p := a.lu()
    l.print("L:", 7, 5)
    u.print("U:", 8, 5)
    p.print("P:", 1, 0)
}
