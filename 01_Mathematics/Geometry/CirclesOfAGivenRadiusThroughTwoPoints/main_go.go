// Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output format (the lines of main_py.py; the cases and the order of the checks follow main_py, the diameter case gives two equal circles; each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
package main

import (
    "fmt"
    "math"
    "strconv"
    "strings"
)

var (
    Two  = "Two circles."
    R0   = "radius of zero"
    Co   = "coincident points gives infinite number of Circles"
    Far  = "separation of points > diameter"
)

type point struct{ x, y float64 }

// 14 significant digits (an exact tie goes to the even digit), shortest form, ".0" on whole numbers
func f14(x float64) string {
    v, _ := strconv.ParseFloat(strconv.FormatFloat(x, 'e', 13, 64), 64)
    s := strconv.FormatFloat(v, 'f', -1, 64)
    if !strings.Contains(s, ".") {
        s += ".0"
    }
    return s
}

func circles(p1, p2 point, r float64) (c1, c2 point, Case string) {
    if r == 0 {
        Case = R0
        return
    }
    if p1 == p2 {
        Case = Co
        return
    }
    dx := p2.x - p1.x
    dy := p2.y - p1.y
    q := math.Hypot(dx, dy)
    if q > 2*r {
        Case = Far
        return
    }
    m := point{(p1.x + p2.x) / 2, (p1.y + p2.y) / 2}
    if q == 2*r {
        return m, m, Two
    }
    d := math.Sqrt(r*r - q*q/4)
    ox := d * dx / q
    oy := d * dy / q
    return point{m.x - oy, m.y + ox}, point{m.x + oy, m.y - ox}, Two
}

var td = []struct {
    p1, p2 point
    r      float64
}{
    {point{0.1234, 0.9876}, point{0.8765, 0.2345}, 2.0},
    {point{0.0000, 2.0000}, point{0.0000, 0.0000}, 1.0},
    {point{0.1234, 0.9876}, point{0.1234, 0.9876}, 2.0},
    {point{0.1234, 0.9876}, point{0.8765, 0.2345}, 0.5},
    {point{0.1234, 0.9876}, point{0.1234, 0.9876}, 0.0},
}

func main() {
    for _, tc := range td {
        fmt.Printf("Through points:\n  Pt(x=%s, y=%s),\n  Pt(x=%s, y=%s)\n  and radius %f\nYou can construct the following circles:\n",
            f14(tc.p1.x), f14(tc.p1.y), f14(tc.p2.x), f14(tc.p2.y), tc.r)
        c1, c2, Case := circles(tc.p1, tc.p2, tc.r)
        if Case == Two {
            fmt.Printf("  Circle(x=%s, y=%s, r=%s)\n", f14(c1.x), f14(c1.y), f14(math.Abs(tc.r)))
            fmt.Printf("  Circle(x=%s, y=%s, r=%s)\n\n", f14(c2.x), f14(c2.y), f14(math.Abs(tc.r)))
        } else {
            fmt.Printf("  ERROR: %s\n\n", Case)
        }
    }
}
