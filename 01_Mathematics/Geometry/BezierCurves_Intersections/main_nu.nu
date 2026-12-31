# Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Both curves are flattened adaptively (symmetric power basis), then the line segments are intersected.
# Nu closures cannot change outer variables, so recursion takes the list of found points and returns the new list.
# Nu runs far slower than the compiled languages, and the plain recursion makes 3.6 million calls (every piece of P
# against every piece of Q), so each call first skips a pair whose curves cannot meet: the bounding boxes (the chord
# box widened by |c1|/4, the most the t(1-t) term can add, plus a small margin) must overlap. That removes only pairs
# that cannot give an intersection, so the points and their order are those of main_py.py.

def bernstein-to-spower [b0: float, b1: float, b2: float] {
    {c0: $b0, c1: ((2.0 * $b1) - $b0 - $b2), c2: $b2}
}

def spline-portion [s: record, t0: float, t1: float] {
    let t0_t0 = $t0 * $t0
    let t0_t1 = $t0 * $t1
    let t1_t1 = $t1 * $t1
    let c2p1m0 = $s.c2 + $s.c1 - $s.c0
    {
        c0: ($s.c0 + ($c2p1m0 * $t0) - ($s.c1 * $t0_t0)),
        c1: (($s.c1 * $t1_t1) - (2.0 * $s.c1 * $t0_t1) + ($s.c1 * $t0_t0)),
        c2: ($s.c0 + ($c2p1m0 * $t1) - ($s.c1 * $t1_t1))
    }
}

def curve-portion [c: record, t0: float, t1: float] {
    {x: (spline-portion $c.x $t0 $t1), y: (spline-portion $c.y $t0 $t1)}
}

def flat-enough [c: record, tol: float] {
    let dx = $c.x.c2 - $c.x.c0
    let dy = $c.y.c2 - $c.y.c0
    let error_squared = 0.125 * (($c.x.c1 * $c.x.c1) + ($c.y.c1 * $c.y.c1))
    let length_squared = ($dx * $dx) + ($dy * $dy)
    $error_squared <= ($length_squared * $tol * $tol)
}

# Returns [x, y] when the segments intersect, otherwise an empty list.
def test-line-segment-intersection [ax0: float, ax1: float, ay0: float, ay1: float, bx0: float, bx1: float, by0: float, by1: float] {
    let anumer = (($bx1 - $bx0) * $ay0 - ($by1 - $by0) * $ax0 + $bx0 * $by1 - $bx1 * $by0)
    let bnumer = -(($ax1 - $ax0) * $by0 - ($ay1 - $ay0) * $bx0 + $ax0 * $ay1 - $ax1 * $ay0)
    let denom = (($ax1 - $ax0) * ($by1 - $by0) - ($ay1 - $ay0) * ($bx1 - $bx0))
    let ta = $anumer / $denom
    let tb = $bnumer / $denom
    if 0.0 <= $ta and $ta <= 1.0 and 0.0 <= $tb and $tb <= 1.0 {
        [((1.0 - $ta) * $ax0 + $ta * $ax1), ((1.0 - $ta) * $ay0 + $ta * $ay1)]
    } else {
        []
    }
}

def too-close [x: float, y: float, pts: list, spacing: float] {
    $pts | any {|p| (($x - $p.0) | math abs) < $spacing and (($y - $p.1) | math abs) < $spacing }
}

def boxes-overlap [a: record, b: record] {
    let eps = 0.000000001
    let axl = ([$a.x.c0, $a.x.c2] | math min) - ($a.x.c1 | math abs) / 4.0 - $eps
    let axh = ([$a.x.c0, $a.x.c2] | math max) + ($a.x.c1 | math abs) / 4.0 + $eps
    let ayl = ([$a.y.c0, $a.y.c2] | math min) - ($a.y.c1 | math abs) / 4.0 - $eps
    let ayh = ([$a.y.c0, $a.y.c2] | math max) + ($a.y.c1 | math abs) / 4.0 + $eps
    let bxl = ([$b.x.c0, $b.x.c2] | math min) - ($b.x.c1 | math abs) / 4.0 - $eps
    let bxh = ([$b.x.c0, $b.x.c2] | math max) + ($b.x.c1 | math abs) / 4.0 + $eps
    let byl = ([$b.y.c0, $b.y.c2] | math min) - ($b.y.c1 | math abs) / 4.0 - $eps
    let byh = ([$b.y.c0, $b.y.c2] | math max) + ($b.y.c1 | math abs) / 4.0 + $eps
    $axl <= $bxh and $bxl <= $axh and $ayl <= $byh and $byl <= $ayh
}

def recursion [tp0: float, tp1: float, tq0: float, tq1: float, P: record, Q: record, tol: float, spacing: float, max_points: int, pts: list] {
    if ($pts | length) == $max_points or not (boxes-overlap (curve-portion $P $tp0 $tp1) (curve-portion $Q $tq0 $tq1)) {
        $pts
    } else if not (flat-enough (curve-portion $P $tp0 $tp1) $tol) {
        let tp_half = (0.5 * $tp0) + (0.5 * $tp1)
        if not (flat-enough (curve-portion $Q $tq0 $tq1) $tol) {
            let tq_half = (0.5 * $tq0) + (0.5 * $tq1)
            let a = (recursion $tp0 $tp_half $tq0 $tq_half $P $Q $tol $spacing $max_points $pts)
            let b = (recursion $tp0 $tp_half $tq_half $tq1 $P $Q $tol $spacing $max_points $a)
            let c = (recursion $tp_half $tp1 $tq0 $tq_half $P $Q $tol $spacing $max_points $b)
            recursion $tp_half $tp1 $tq_half $tq1 $P $Q $tol $spacing $max_points $c
        } else {
            let a = (recursion $tp0 $tp_half $tq0 $tq1 $P $Q $tol $spacing $max_points $pts)
            recursion $tp_half $tp1 $tq0 $tq1 $P $Q $tol $spacing $max_points $a
        }
    } else if not (flat-enough (curve-portion $Q $tq0 $tq1) $tol) {
        let tq_half = (0.5 * $tq0) + (0.5 * $tq1)
        let a = (recursion $tp0 $tp1 $tq0 $tq_half $P $Q $tol $spacing $max_points $pts)
        recursion $tp0 $tp1 $tq_half $tq1 $P $Q $tol $spacing $max_points $a
    } else {
        let p1 = (curve-portion $P $tp0 $tp1)
        let q1 = (curve-portion $Q $tq0 $tq1)
        let xy = (test-line-segment-intersection $p1.x.c0 $p1.x.c2 $p1.y.c0 $p1.y.c2 $q1.x.c0 $q1.x.c2 $q1.y.c0 $q1.y.c2)
        if ($xy | length) == 2 and not (too-close $xy.0 $xy.1 $pts $spacing) {
            $pts | append [$xy]
        } else {
            $pts
        }
    }
}

let P = {x: (bernstein-to-spower -1.0 0.0 1.0), y: (bernstein-to-spower 0.0 10.0 0.0)}
let Q = {x: (bernstein-to-spower 2.0 -8.0 2.0), y: (bernstein-to-spower 1.0 2.0 3.0)}
let flatness_tolerance = 0.001
let point_spacing = 0.000001  # max norm minimum spacing
let max_points = 10
let found = (recursion 0.0 1.0 0.0 1.0 $P $Q $flatness_tolerance $point_spacing $max_points [])
for p in $found {
    let x = ($p.0 | into string --decimals 6)
    let y = ($p.1 | into string --decimals 6)
    print $"\(($x), ($y)\)"
}
