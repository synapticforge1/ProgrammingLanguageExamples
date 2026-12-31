// Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

type vector struct {
    x, y, z float64
}

var (
    a = vector{3, 4, 5}
    b = vector{4, 3, 5}
    c = vector{-5, -12, -13}
)

func dot(a, b vector) float64 {
    return a.x*b.x + a.y*b.y + a.z*b.z
}

func cross(a, b vector) vector {
    return vector{a.y*b.z - a.z*b.y, a.z*b.x - a.x*b.z, a.x*b.y - a.y*b.x}
}

func s3(a, b, c vector) float64 {
    return dot(a, cross(b, c))
}

func v3(a, b, c vector) vector {
    return cross(a, cross(b, c))
}

// show prints a vector like main_py.py does: (x, y, z) with whole numbers.
func show(v vector) string {
    return fmt.Sprintf("(%d, %d, %d)", int64(v.x), int64(v.y), int64(v.z))
}

func main() {
    fmt.Printf("a = %s;  b = %s;  c = %s\n", show(a), show(b), show(c))
    fmt.Printf("a . b = %d\n", int64(dot(a, b)))
    fmt.Printf("a x b = %s\n", show(cross(a, b)))
    fmt.Printf("a . (b x c) = %d\n", int64(s3(a, b, c)))
    fmt.Printf("a x (b x c) = %s\n", show(v3(a, b, c)))
}
