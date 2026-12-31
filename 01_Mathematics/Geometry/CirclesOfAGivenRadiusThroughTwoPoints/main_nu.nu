# Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# each value rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14
# digits before the point, round that, scale back (assumes 1e-9 < |x| < 1e14, where the scale is an exact power of ten);
# Nu prints a float in the shortest form, without ".0" on a whole number, so that is added
def fmt [x: float] {
    if $x == 0.0 { return "0.0" }
    let a = ($x | math abs)
    mut s = 1.0
    while ($a * $s) < 1e13 { $s = $s * 10.0 }
    while ($a * $s) >= 1e14 { $s = $s / 10.0 }
    let v = $a * $s
    mut n = ($v | math floor)
    let d = $v - $n
    if $d > 0.5 or ($d == 0.5 and ($n mod 2) == 1) { $n = $n + 1 }
    let out = $n / $s
    let t = ((if $x < 0 { -$out } else { $out }) | into string)
    if ($t | str contains ".") or ($t | str contains "e") { $t } else { $"($t).0" }
}

# an error text, or the two circles
def circles_from_p1p2r [p1: record, p2: record, r: float] {
    if $r == 0.0 { return {err: "radius of zero"} }
    if $p1.x == $p2.x and $p1.y == $p2.y { return {err: "coincident points gives infinite number of Circles"} }
    # delta x, delta y between points
    let dx = $p2.x - $p1.x
    let dy = $p2.y - $p1.y
    # dist between points
    let q = (($dx * $dx + $dy * $dy) | math sqrt)
    if $q > 2.0 * $r { return {err: "separation of points > diameter"} }
    # halfway point
    let x3 = ($p1.x + $p2.x) / 2
    let y3 = ($p1.y + $p2.y) / 2
    # distance along the mirror line
    let d = (($r * $r - ($q / 2) * ($q / 2)) | math sqrt)
    let ar = ($r | math abs)
    {c1: {x: ($x3 - $d * $dy / $q), y: ($y3 + $d * $dx / $q), r: $ar}, c2: {x: ($x3 + $d * $dy / $q), y: ($y3 - $d * $dx / $q), r: $ar}}
}

def show [c: record] {
    $"  Circle\(x=(fmt $c.x), y=(fmt $c.y), r=(fmt $c.r)\)"
}

let tests = [
    [{x: 0.1234, y: 0.9876}, {x: 0.8765, y: 0.2345}, 2.0]
    [{x: 0.0, y: 2.0}, {x: 0.0, y: 0.0}, 1.0]
    [{x: 0.1234, y: 0.9876}, {x: 0.1234, y: 0.9876}, 2.0]
    [{x: 0.1234, y: 0.9876}, {x: 0.8765, y: 0.2345}, 0.5]
    [{x: 0.1234, y: 0.9876}, {x: 0.1234, y: 0.9876}, 0.0]
]

for t in $tests {
    let p1 = $t.0
    let p2 = $t.1
    let r = $t.2
    print $"Through points:\n  Pt\(x=(fmt $p1.x), y=(fmt $p1.y)\),\n  Pt\(x=(fmt $p2.x), y=(fmt $p2.y)\)\n  and radius ($r | into string --decimals 6)\nYou can construct the following circles:"
    let res = (circles_from_p1p2r $p1 $p2 $r)
    if ($res | get -o err) != null {
        print $"  ERROR: ($res.err)\n"
    } else {
        print $"(show $res.c1)\n(show $res.c2)\n"
    }
}
