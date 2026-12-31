# Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# A polygon is a list of [x y] vertices (whole numbers, so Nu integers are exact).
def get-axes [poly: list] {
    let n = ($poly | length)
    0..<$n | each {|i|
        let v1 = ($poly | get $i)
        let v2 = ($poly | get (if ($i + 1) == $n { 0 } else { $i + 1 }))
        let ex = ($v1 | get 0) - ($v2 | get 0)
        let ey = ($v1 | get 1) - ($v2 | get 1)
        [(0 - $ey) $ex]
    }
}

def project-onto-axis [poly: list, axis: list] {
    let ps = ($poly | each {|v| ($axis | get 0) * ($v | get 0) + ($axis | get 1) * ($v | get 1) })
    { min: ($ps | math min), max: ($ps | math max) }
}

def projections-overlap [p1: record, p2: record] {
    not ($p1.max < $p2.min or $p2.max < $p1.min)
}

def rect-to-polygon [r: record] {
    [[$r.x $r.y] [$r.x ($r.y + $r.h)] [($r.x + $r.w) ($r.y + $r.h)] [($r.x + $r.w) $r.y]]
}

def polygon-overlaps-rect [poly1: list, rect: record] {
    let poly2 = (rect-to-polygon $rect)
    (get-axes $poly1) ++ (get-axes $poly2)
    | all {|axis| projections-overlap (project-onto-axis $poly1 $axis) (project-onto-axis $poly2 $axis) }
}

def poly-string [poly: list] {
    "{ " + ($poly | each {|v| $"{($v | get 0), ($v | get 1)}" } | str join ", ") + " }"
}

def py-bool [b: bool] {
    if $b { "True" } else { "False" }
}

let poly = [[0 0] [0 2] [1 4] [2 2] [2 0]]
let rects = [{x: 4, y: 0, w: 2, h: 2} {x: 1, y: 0, w: 8, h: 2}]
for k in 0..<2 {
    let rect = ($rects | get $k)
    let n = $k + 1
    print $"poly = (poly-string $poly),   rect($n) = (poly-string (rect-to-polygon $rect))   =>   poly and rect($n) overlap? (py-bool (polygon-overlaps-rect $poly $rect))"
}
