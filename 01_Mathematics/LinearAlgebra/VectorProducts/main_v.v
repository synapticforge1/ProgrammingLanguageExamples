// Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
struct Vector {
    x f64
    y f64
    z f64
}

const (
    a = Vector{3, 4, 5}
    b = Vector{4, 3, 5}
    c = Vector{-5, -12, -13}
)

fn dot(a Vector, b Vector) f64 {
    return a.x*b.x + a.y*b.y + a.z*b.z
}

fn cross(a Vector, b Vector) Vector {
    return Vector{a.y*b.z - a.z*b.y, a.z*b.x - a.x*b.z, a.x*b.y - a.y*b.x}
}

fn s3(a Vector, b Vector, c Vector) f64 {
    return dot(a, cross(b, c))
}

fn v3(a Vector, b Vector, c Vector) Vector {
    return cross(a, cross(b, c))
}

// show prints a vector like main_py.py does: (x, y, z) with whole numbers.
fn show(v Vector) string {
    return '(${int(v.x)}, ${int(v.y)}, ${int(v.z)})'
}

fn main() {
    println('a = ${show(a)};  b = ${show(b)};  c = ${show(c)}')
    println('a . b = ${int(dot(a, b))}')
    println('a x b = ${show(cross(a, b))}')
    println('a . (b x c) = ${int(s3(a, b, c))}')
    println('a x (b x c) = ${show(v3(a, b, c))}')
}
