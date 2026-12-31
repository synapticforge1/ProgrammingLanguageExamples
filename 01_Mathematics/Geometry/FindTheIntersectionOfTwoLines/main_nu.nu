# Rosetta Code: Find the intersection of two lines - https://rosettacode.org/wiki/Find_the_intersection_of_two_lines
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# a whole number gets ".0", like Python's repr (the result here is exactly 5.0)
def fmt [x: float] {
    let t = ($x | into string)
    if ($t | str contains ".") { $t } else { $t + ".0" }
}

def line_intersect [ax1: float, ay1: float, ax2: float, ay2: float, bx1: float, by1: float, bx2: float, by2: float] {
    let d = ($by2 - $by1) * ($ax2 - $ax1) - ($bx2 - $bx1) * ($ay2 - $ay1)
    if $d == 0.0 { return null }
    let ua = (($bx2 - $bx1) * ($ay1 - $by1) - ($by2 - $by1) * ($ax1 - $bx1)) / $d
    let ub = (($ax2 - $ax1) * ($ay1 - $by1) - ($ay2 - $ay1) * ($ax1 - $bx1)) / $d
    if not (0.0 <= $ua and $ua <= 1.0 and 0.0 <= $ub and $ub <= 1.0) { return null }
    [($ax1 + $ua * ($ax2 - $ax1)), ($ay1 + $ua * ($ay2 - $ay1))]
}

let pt = (line_intersect 4.0 0.0 6.0 10.0 0.0 3.0 10.0 7.0)
if $pt == null {
    print "None"
} else {
    print $"\((fmt $pt.0), (fmt $pt.1)\)"
}
