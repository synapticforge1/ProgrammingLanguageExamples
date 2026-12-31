# Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The mesh is a list of points and a list of quad faces (indexes into the points), as in the Python and Go solutions.

# each value rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14
# digits before the point, round that, scale back (assumes 1e-9 < |x| < 1e14, where the scale is an exact power of ten);
# Nu prints a float in the shortest form, without ".0" on a whole number, so that is added; zero prints as 0.0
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

def vadd [a: list<float>, b: list<float>] { [($a.0 + $b.0), ($a.1 + $b.1), ($a.2 + $b.2)] }
def vdiv [a: list<float>, d: float] { [($a.0 / $d), ($a.1 / $d), ($a.2 / $d)] }
def vmul [a: list<float>, m: float] { [($a.0 * $m), ($a.1 * $m), ($a.2 * $m)] }

# one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
def subdivide [pts: list<list<float>>, faces: list<list<int>>] {
    let np = ($pts | length)
    let nf = ($faces | length)

    # face point: average of the face's points
    mut fp = []
    for f in 0..<$nf {
        let q = ($faces | get $f)
        let sum = (vadd (vadd (vadd ($pts | get ($q | get 0)) ($pts | get ($q | get 1))) ($pts | get ($q | get 2))) ($pts | get ($q | get 3)))
        $fp = ($fp | append [(vdiv $sum 4.0)])
    }

    # edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
    mut keys = []
    for f in 0..<$nf {
        let q = ($faces | get $f)
        for k in 0..<4 {
            let a = ($q | get $k)
            let b = ($q | get (($k + 1) mod 4))
            let lo = (if $a < $b { $a } else { $b })
            let hi = (if $a < $b { $b } else { $a })
            $keys = ($keys | append [((($lo * 1000) + $hi) * 1000 + $f)])
        }
    }
    let keys = ($keys | sort)
    let nk = ($keys | length)
    mut elo = []
    mut ehi = []
    mut ec = []
    mut ep = []
    mut eidx = {}
    mut i = 0
    while $i < $nk {
        let key = ($keys | get $i)
        let lo = ($key // 1000000)
        let hi = (($key // 1000) mod 1000)
        let f1 = ($key mod 1000)
        mut f2 = $f1
        if ($i + 1) < $nk {
            let nxt = ($keys | get ($i + 1))
            if ($nxt // 1000) == ($key // 1000) {
                $f2 = ($nxt mod 1000)
                $i = $i + 2
            } else {
                $i = $i + 1
            }
        } else {
            $i = $i + 1
        }
        let c = (vdiv (vadd ($pts | get $lo) ($pts | get $hi)) 2.0)
        let cfp = (vdiv (vadd ($fp | get $f1) ($fp | get $f2)) 2.0)
        let p = (vdiv (vadd $c $cfp) 2.0)
        $eidx = ($eidx | insert $"($lo)_($hi)" ($elo | length))
        $elo = ($elo | append [$lo])
        $ehi = ($ehi | append [$hi])
        $ec = ($ec | append [$c])
        $ep = ($ep | append [$p])
    }
    let ne = ($elo | length)

    # sums of the face points and of the edge centers around each point
    mut tf = (0..<$np | each { [0.0, 0.0, 0.0] })
    mut te = (0..<$np | each { [0.0, 0.0, 0.0] })
    mut cf = (0..<$np | each { 0 })
    mut ce = (0..<$np | each { 0 })
    for f in 0..<$nf {
        let q = ($faces | get $f)
        for k in 0..<4 {
            let v = ($q | get $k)
            $tf = ($tf | update $v (vadd ($tf | get $v) ($fp | get $f)))
            $cf = ($cf | update $v (($cf | get $v) + 1))
        }
    }
    for e in 0..<$ne {
        for v in [($elo | get $e), ($ehi | get $e)] {
            $te = ($te | update $v (vadd ($te | get $v) ($ec | get $e)))
            $ce = ($ce | update $v (($ce | get $v) + 1))
        }
    }

    # new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
    mut newp = []
    for v in 0..<$np {
        let n = (($cf | get $v) | into float)
        let m1 = (($n - 3.0) / $n)
        let m2 = (1.0 / $n)
        let m3 = (2.0 / $n)
        let afp = (vdiv ($tf | get $v) $n)
        let ame = (vdiv ($te | get $v) (($ce | get $v) | into float))
        let p1 = (vmul ($pts | get $v) $m1)
        let p2 = (vmul $afp $m2)
        let p3 = (vmul $ame $m3)
        let p4 = (vadd $p1 $p2)
        $newp = ($newp | append [(vadd $p4 $p3)])
    }
    $newp = ($newp | append $fp | append $ep)

    # each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
    mut newf = []
    for f in 0..<$nf {
        let q = ($faces | get $f)
        mut ed = []
        for k in 0..<4 {
            let a = ($q | get $k)
            let b = ($q | get (($k + 1) mod 4))
            let lo = (if $a < $b { $a } else { $b })
            let hi = (if $a < $b { $b } else { $a })
            $ed = ($ed | append [($np + $nf + ($eidx | get $"($lo)_($hi)"))])
        }
        for k in 0..<4 {
            $newf = ($newf | append [[($q | get $k), ($ed | get $k), ($np + $f), ($ed | get (($k + 3) mod 4))]])
        }
    }
    [$newp, $newf]
}

mut points = [
    [-1.0, 1.0, 1.0], [-1.0, -1.0, 1.0], [1.0, -1.0, 1.0], [1.0, 1.0, 1.0],
    [1.0, -1.0, -1.0], [1.0, 1.0, -1.0], [-1.0, -1.0, -1.0], [-1.0, 1.0, -1.0]
]
mut faces = [
    [0, 1, 2, 3], [3, 2, 4, 5], [5, 4, 6, 7], [7, 0, 3, 5], [7, 6, 1, 0], [6, 1, 2, 4]
]
print "Catmull-Clark subdivision of a cube, 2 iterations"
for it in 1..2 {
    let r = (subdivide $points $faces)
    $points = ($r | get 0)
    $faces = ($r | get 1)
    print $"iteration ($it): ($points | length) points, ($faces | length) faces"
}
print "points"
for i in 0..<($points | length) {
    let p = ($points | get $i)
    print $"($i) (fmt $p.0) (fmt $p.1) (fmt $p.2)"
}
print "faces"
for i in 0..<($faces | length) {
    let f = ($faces | get $i)
    print $"($i) ($f.0) ($f.1) ($f.2) ($f.3)"
}
