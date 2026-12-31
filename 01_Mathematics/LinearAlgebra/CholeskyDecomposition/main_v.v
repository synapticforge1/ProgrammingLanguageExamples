// Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and the output format of main_py.py. See ATTRIBUTION.md. The packed Symmetric and Lower types and cholesky_lower are the RC code; the print methods now expand them to full rows.
import math

// Symmetric and Lower use a packed representation that stores only
// the Lower triangle.
 
struct Symmetric {
    order int
    ele   []f64
}
 
struct Lower  {
mut:
    order int
    ele   []f64
}

fn print_rows(rows [][]f64) {
    for r in rows {
        mut parts := []string{}
        for e in r {
            parts << '${e:9.5f}'
        }
        println(parts.join(', '))
    }
}
 
// Symmetric.print prints a square matrix from the packed representation,
// printing the upper triange as a transpose of the Lower.
fn (s Symmetric) print() {
    mut rows := [][]f64{len: s.order}
    mut row, mut diag := 1, 0
    mut r := 0
    for i, e in s.ele {
        rows[r] << e
        if i == diag {
            for j, col := diag+row, row; col < s.order; j += col {
                rows[r] << s.ele[j]
                col++
            }
            r++
            row++
            diag += row
        }
    }
    print_rows(rows)
}
 
// Lower.print prints a square matrix from the packed representation,
// printing the upper triangle as all zeros.
fn (l Lower) print() {
    mut rows := [][]f64{len: l.order}
    mut row, mut diag := 1, 0
    mut r := 0
    for i, e in l.ele {
        rows[r] << e
        if i == diag {
            for _ in row..l.order {
                rows[r] << 0.0
            }
            r++
            row++
            diag += row
        }
    }
    print_rows(rows)
}
 
// cholesky_lower returns the cholesky decomposition of a Symmetric real
// matrix.  The matrix must be positive definite but this is not checked.
fn (a Symmetric) cholesky_lower() Lower {
    mut l := Lower{a.order, []f64{len: a.ele.len}}
    mut row, mut col := 1, 1
    mut dr := 0 // index of diagonal element at end of row
    mut dc := 0 // index of diagonal element at top of column
    for i, e in a.ele {
        if i < dr {
            d := (e - l.ele[i]) / l.ele[dc]
            l.ele[i] = d
            mut ci, mut cx := col, dc
            for j := i + 1; j <= dr; j++ {
                cx += ci
                ci++
                l.ele[j] += d * l.ele[cx]
            }
            col++
            dc += col
        } else {
            l.ele[i] = math.sqrt(e - l.ele[i])
            row++
            dr += row
            col = 1
            dc = 0
        }
    }
    return l
}
 
fn main() {
    demo(1, Symmetric{3, [
        f64(25),
        15, 18,
        -5, 0, 11]})
    println('')
    demo(2, Symmetric{4, [
        f64(18),
        22, 70,
        54, 86, 174,
        42, 62, 134, 106]})
}
 
fn demo(n int, a Symmetric) {
    println('Test ${n}: ')
    a.print()
    println('')
    println('Lower Cholesky ${n}: ')
    a.cholesky_lower().print()
}
