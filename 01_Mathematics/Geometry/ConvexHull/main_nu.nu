# Rosetta Code: Convex hull - https://rosettacode.org/wiki/Convex_hull
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# true if the three points make a counter-clockwise turn
def ccw [a: record, b: record, c: record] {
    (($b.x - $a.x) * ($c.y - $a.y)) > (($b.y - $a.y) * ($c.x - $a.x))
}

def convex_hull [pts: list] {
    if ($pts | is-empty) { return [] }
    # sort-by is stable, so ties in x keep input order as main_py.py's list.sort does
    let p = ($pts | sort-by x)
    mut h = []

    # lower hull
    for pt in $p {
        while ($h | length) >= 2 and not (ccw ($h | get (($h | length) - 2)) ($h | last) $pt) {
            $h = ($h | drop 1)
        }
        $h = ($h | append $pt)
    }

    # upper hull
    let t = ($h | length) + 1
    # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
    for i in (0..(($p | length) - 2) | reverse) {
        let pt = ($p | get $i)
        while ($h | length) >= $t and not (ccw ($h | get (($h | length) - 2)) ($h | last) $pt) {
            $h = ($h | drop 1)
        }
        $h = ($h | append $pt)
    }

    $h | drop 1
}

let points = [
    [16 3] [12 17] [0 6] [-4 -6] [16 6]
    [16 -7] [16 -3] [17 -4] [5 19] [19 -8]
    [3 16] [12 13] [3 -4] [17 5] [-3 15]
    [-3 -9] [0 11] [-9 -3] [-4 -2] [12 10]
] | each {|q| {x: $q.0, y: $q.1}}

let hull = (convex_hull $points)
let text = ($hull | each {|q| $"\(($q.x), ($q.y)\)"} | str join ", ")
print $"Convex Hull: [($text)]"
