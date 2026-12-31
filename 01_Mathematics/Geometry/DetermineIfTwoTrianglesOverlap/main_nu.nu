# Rosetta Code: Determine if two triangles overlap - https://rosettacode.org/wiki/Determine_if_two_triangles_overlap
# Transliterated from main_py.py (Rosetta Code has no Nu solution), with the determinant written out as the 2D formula of the RC C solution (the same value as numpy's 3x3 one for these inputs). Task text: GFDL 1.3. See ATTRIBUTION.md.
# A triangle is a list of six numbers: x1, y1, x2, y2, x3, y3. The eight cases are those of main_py.py; each prints the result, then the expected result.

def det2d [t: list<float>] {
    $t.0 * ($t.3 - $t.5) + $t.2 * ($t.5 - $t.1) + $t.4 * ($t.1 - $t.3)
}

# Points on the boundary are considered as colliding when on_boundary, else they are not
def chk-edge [t: list<float>, eps: float, on_boundary: bool] {
    if $on_boundary { (det2d $t) < $eps } else { (det2d $t) <= $eps }
}

# Triangles must be expressed anti-clockwise: swap the 2nd and 3rd points when allowed (a negative determinant otherwise fails, here as the empty list)
def check-winding [t: list<float>, allow_reversed: bool] {
    if (det2d $t) < 0.0 {
        if $allow_reversed { [$t.0 $t.1 $t.4 $t.5 $t.2 $t.3] } else { [] }
    } else { $t }
}

# one direction: does every edge of a have all of b's points on its external side?
def separated [a: list<float>, b: list<float>, eps: float, on_boundary: bool] {
    [0 1 2] | any {|i|
        let j = ($i + 1) mod 3
        [0 1 2] | all {|k|
            chk-edge [($a | get (2 * $i)) ($a | get (2 * $i + 1)) ($a | get (2 * $j)) ($a | get (2 * $j + 1)) ($b | get (2 * $k)) ($b | get (2 * $k + 1))] $eps $on_boundary
        }
    }
}

def tri-tri-2d [a1: list<float>, a2: list<float>, allow_reversed: bool, on_boundary: bool] {
    let eps = 0.0
    let t1 = (check-winding $a1 $allow_reversed)
    let t2 = (check-winding $a2 $allow_reversed)
    if ($t1 | is-empty) or ($t2 | is-empty) { return false }
    # For each edge E of one triangle, if all points of the other lie on the external side of E the triangles do not collide.
    not ((separated $t1 $t2 $eps $on_boundary) or (separated $t2 $t1 $eps $on_boundary))
}

def show [got: bool, expected: bool] {
    let g = if $got { "True" } else { "False" }
    let e = if $expected { "True" } else { "False" }
    print $"($g) ($e)"
}

show (tri-tri-2d [0 0 5 0 0 5] [0 0 5 0 0 6] false true) true
show (tri-tri-2d [0 0 0 5 5 0] [0 0 0 6 5 0] true true) true
show (tri-tri-2d [0 0 5 0 0 5] [-10 0 -5 0 -1 6] false true) false
show (tri-tri-2d [0 0 5 0 2.5 5] [0 4 2.5 -1 5 4] false true) true
show (tri-tri-2d [0 0 1 1 0 2] [2 1 3 0 3 2] false true) false
show (tri-tri-2d [0 0 1 1 0 2] [2 1 3 -2 3 4] false true) false
# Barely touching
show (tri-tri-2d [0 0 1 0 0 1] [1 0 2 0 1 1] false true) true
show (tri-tri-2d [0 0 1 0 0 1] [1 0 2 0 1 1] false false) false
