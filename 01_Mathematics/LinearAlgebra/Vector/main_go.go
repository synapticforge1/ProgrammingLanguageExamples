// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output format (the output of main_py.py, each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
package main

import (
    "fmt"
    "math"
    "strconv"
    "strings"
)

type vector []float64

// the vector of the given slope and length, as main_py.py builds it
func fromSlope(slope, length float64) vector {
    angle := math.Atan(slope)
    return vector{length * math.Sin(angle), length * math.Cos(angle)}
}

func (v vector) add(v2 vector) vector {
    r := make([]float64, len(v))
    for i, vi := range v {
        r[i] = vi + v2[i]
    }
    return r
}

func (v vector) sub(v2 vector) vector {
    r := make([]float64, len(v))
    for i, vi := range v {
        r[i] = vi - v2[i]
    }
    return r
}

func (v vector) scalarMul(s float64) vector {
    r := make([]float64, len(v))
    for i, vi := range v {
        r[i] = vi * s
    }
    return r
}

func (v vector) scalarDiv(s float64) vector {
    r := make([]float64, len(v))
    for i, vi := range v {
        r[i] = vi / s
    }
    return r
}

// 14 significant digits (an exact tie goes to the even digit), shortest form, ".0" on whole numbers
func f14(x float64) string {
    v, _ := strconv.ParseFloat(strconv.FormatFloat(x, 'e', 13, 64), 64)
    s := strconv.FormatFloat(v, 'f', -1, 64)
    if !strings.Contains(s, ".") {
        s += ".0"
    }
    return s
}

func (v vector) String() string {
    return "Vector(slope=" + f14(v[1]/v[0]) + ", length=" + f14(math.Sqrt(v[0]*v[0]+v[1]*v[1])) + ")"
}

func main() {
    v1 := fromSlope(1, 1)
    fmt.Println("Pretty print:")
    fmt.Println(v1)
    fmt.Println()
    fmt.Println("Addition:")
    v2 := v1.add(v1)
    fmt.Println(v2)
    fmt.Println()
    fmt.Println("Subtraction:")
    fmt.Println(v2.sub(v1))
    fmt.Println()
    fmt.Println("Multiplication:")
    fmt.Println(v1.scalarMul(2))
    fmt.Println()
    fmt.Println("Division:")
    fmt.Println(v2.scalarDiv(2))
}
