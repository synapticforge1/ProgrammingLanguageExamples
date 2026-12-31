# Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Grid algorithm of the Rosetta Code Go solution. The points come from the shared minstd generator (state starts at 1,
# state = state * 48271 mod 2147483647; a coordinate is (state mod 100000000) / 1e6, x then y).
# Nu has no hash map and copies a list on every update, so the cell histogram is replaced by a sort of the cell keys and
# a two-pointer sweep that counts the points in the three key ranges of the 3x3 block (same counts, same filter); the
# final step compares the few remaining points cell by cell in index order. Fixed decimals are printed from the value
# times 1e6 (coordinates) or 1e10 (distance) as an integer.

def distance [x1: float, y1: float, x2: float, y2: float] {
    let dx = $x2 - $x1
    let dy = $y2 - $y1
    ($dx * $dx + $dy * $dy) | math sqrt
}

# the cell key of every point: floor(x * inv_b) * mx + floor(y * inv_b)
def cell_keys [xs: list, ys: list, inv_b: float, mx: int] {
    $xs | zip $ys | each {|p| (($p.0 * $inv_b) | into int) * $mx + (($p.1 * $inv_b) | into int) }
}

# for every point, how many points lie in its 3x3 block of cells (itself included)
def neighbour_counts [keys: list, mx: int] {
    let n = ($keys | length)
    let sorted = ($keys | enumerate | sort-by item index)
    let sk = ($sorted | get item)
    let si = ($sorted | get index)
    mut cnt_sorted = (0..<$n | each {0})
    for dc in [(-1 * $mx) 0 $mx] {
        let col = (generate {|st|
            if $st.i >= $n { return {} }
            mut lo = $st.lo
            mut hi = $st.hi
            let k = ($sk | get $st.i)
            while $lo < $n and ($sk | get $lo) < ($k + $dc - 1) { $lo = $lo + 1 }
            while $hi < $n and ($sk | get $hi) <= ($k + $dc + 1) { $hi = $hi + 1 }
            {out: ($hi - $lo), next: {i: ($st.i + 1), lo: $lo, hi: $hi}}
        } {i: 0, lo: 0, hi: 0})
        $cnt_sorted = ($cnt_sorted | zip $col | each {|p| $p.0 + $p.1 })
    }
    # back to the original order
    $si | zip $cnt_sorted | sort-by 0 | each {|p| $p.1 }
}

# returns [x1 y1 x2 y2] of the closest pair
def closest_pair [px: list, py: list] {
    let scale = 100.0
    mut xs = $px
    mut ys = $py
    mut dxi = 0.0
    mut j = 1
    loop {
        let n = ($xs | length)
        let rp = $j mod $n
        let xi = ($xs | get $rp)
        let yi = ($ys | get $rp)
        $dxi = 2.0 * $scale
        for p in 0..<$n {
            if $p != $rp {
                let dq = (distance $xi $yi ($xs | get $p) ($ys | get $p))
                if $dq < $dxi { $dxi = $dq }
            }
        }
        let inv_b = 3.0 / $dxi
        let mx = (($scale * $inv_b) | into int) + 1
        let keys = (cell_keys $xs $ys $inv_b $mx)
        let counts = (neighbour_counts $keys $mx)
        let keep = ($counts | enumerate | where item > 1 | get index)
        if ($keep | is-empty) { break }
        let cx = $xs
        let cy = $ys
        $xs = ($keep | each {|i| $cx | get $i })
        $ys = ($keep | each {|i| $cy | get $i })
        $j = $j + 1
    }
    let n = ($xs | length)
    let inv_b2 = 1.0 / $dxi
    let mx2 = (($scale * $inv_b2) | into int) + 1
    let keys = (cell_keys $xs $ys $inv_b2 $mx2)
    mut minimum = $scale * 2.0
    mut result = []
    for ip in 0..<$n {
        for ofs in [(-1 * $mx2 - 1) (-1 * $mx2) (-1 * $mx2 + 1) -1 0 1 ($mx2 - 1) $mx2 ($mx2 + 1)] {
            let want = ($keys | get $ip) + $ofs
            for iq in 0..<$n {
                if $iq != $ip and ($keys | get $iq) == $want {
                    let d1 = (distance ($xs | get $ip) ($ys | get $ip) ($xs | get $iq) ($ys | get $iq))
                    if $d1 < $minimum {
                        $minimum = $d1
                        $result = [($xs | get $ip) ($ys | get $ip) ($xs | get $iq) ($ys | get $iq)]
                    }
                }
            }
        }
    }
    $result
}

# value * scale rounded to an integer, printed with `digits` decimals
def fixed [v: float, scale: float, digits: int] {
    let k = (($v * $scale) | math round | into int)
    let unit = (10 ** $digits)
    let frac = ($k mod $unit | into string | fill --alignment right --character '0' --width $digits)
    $"($k // $unit).($frac)"
}

let n = 20000
# one record per point, in minstd order: x from the first state, y from the second
let pts = (generate {|st|
    if $st.i >= $n { return {} }
    let s1 = ($st.s * 48271) mod 2147483647
    let s2 = ($s1 * 48271) mod 2147483647
    {out: [(($s1 mod 100000000) / 1000000.0) (($s2 mod 100000000) / 1000000.0)], next: {i: ($st.i + 1), s: $s2}}
} {i: 0, s: 1})
let px = ($pts | each {|p| $p.0 })
let py = ($pts | each {|p| $p.1 })
let r = (closest_pair $px $py)
if not ($r | is-empty) {
    print $"Point 1: {X: (fixed $r.0 1000000.0 6), Y: (fixed $r.1 1000000.0 6)}"
    print $"Point 2: {X: (fixed $r.2 1000000.0 6), Y: (fixed $r.3 1000000.0 6)}"
    print $"Distance: (fixed (distance $r.0 $r.1 $r.2 $r.3) 10000000000.0 10)"
}
