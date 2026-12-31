# Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def dot [v1: list<float>, v2: list<float>] {
    ($v1.0 * $v2.0) + ($v1.1 * $v2.1)
}

def get-axes [poly: list] {
    let n = ($poly | length)
    0..<$n | each {|i|
        let v1 = ($poly | get $i)
        let j = if ($i + 1) == $n { 0 } else { $i + 1 }
        let v2 = ($poly | get $j)
        let ex = ($v1.0 - $v2.0)
        let ey = ($v1.1 - $v2.1)
        [(-1.0 * $ey) $ex]
    }
}

def project-onto-axis [poly: list, axis: list<float>] {
    mut min_proj = (dot $axis ($poly | get 0))
    mut max_proj = $min_proj
    for i in 1..<($poly | length) {
        let p = (dot $axis ($poly | get $i))
        if $p < $min_proj {
            $min_proj = $p
        } else if $p > $max_proj {
            $max_proj = $p
        }
    }
    [$min_proj $max_proj]
}

def projections-overlap [proj1: list<float>, proj2: list<float>] {
    not ($proj1.1 < $proj2.0 or $proj2.1 < $proj1.0)
}

def polygons-overlap [poly1: list, poly2: list] {
    let axes = ((get-axes $poly1) ++ (get-axes $poly2))
    mut result = true
    for axis in $axes {
        let proj1 = (project-onto-axis $poly1 $axis)
        let proj2 = (project-onto-axis $poly2 $axis)
        if not (projections-overlap $proj1 $proj2) {
            $result = false
            break
        }
    }
    $result
}

def poly-str [poly: list] {
    let parts = ($poly | each {|p| $"{($p.0 | into int), ($p.1 | into int)}" })
    "{" + ($parts | str join ", ") + "}"
}

def report [n1: string, p1: list, n2: string, p2: list] {
    let r = if (polygons-overlap $p1 $p2) { "True" } else { "False" }
    print $"($n1) = (poly-str $p1), \n($n2) = (poly-str $p2) \n=> ($n1) and ($n2) overlap? ($r)\n"
}

let poly1 = [[0.0 0.0] [0.0 2.0] [1.0 4.0] [2.0 2.0] [2.0 0.0]]
let poly2 = [[4.0 0.0] [4.0 2.0] [5.0 4.0] [6.0 2.0] [6.0 0.0]]
let poly3 = [[1.0 0.0] [1.0 2.0] [5.0 4.0] [9.0 2.0] [9.0 0.0]]

report "poly1" $poly1 "poly2" $poly2
report "poly1" $poly1 "poly3" $poly3
report "poly2" $poly2 "poly3" $poly3
