# Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
# Transliterated from main_v.v (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# solve returns x with a * x = b (a square, non-singular), using
# Gaussian elimination with partial pivoting.
def solve [a: list, b: list] {
    let n = ($b | length)
    mut m = $a
    mut x = $b
    for col in 0..<$n {
        mut piv = $col
        for r in ($col + 1)..<$n {
            if ($m | get $r | get $col | math abs) > ($m | get $piv | get $col | math abs) { $piv = $r }
        }
        if $piv != $col {
            let row = ($m | get $col)
            $m = ($m | update $col ($m | get $piv) | update $piv $row)
            let t = ($x | get $col)
            $x = ($x | update $col ($x | get $piv) | update $piv $t)
        }
        let top = ($m | get $col)
        for r in ($col + 1)..<$n {
            let factor = ($m | get $r | get $col) / ($top | get $col)
            $m = ($m | update $r ($m | get $r | zip $top | each {|e| $e.0 - $factor * $e.1 }))
            $x = ($x | update $r (($x | get $r) - $factor * ($x | get $col)))
        }
    }
    mut out = (1..$n | each { 0.0 })
    # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
    for i in (0..<$n | reverse) {
        mut s = ($x | get $i)
        for c in ($i + 1)..<$n { $s = $s - ($m | get $i | get $c) * ($out | get $c) }
        $out = ($out | update $i ($s / ($m | get $i | get $i)))
    }
    $out
}

# polyfit returns the coefficients (highest degree first) of the
# polynomial of that degree minimising the squared error on (xs, ys).
def polyfit [xs: list, ys: list, degree: int] {
    # Powers of x, computed once: item i of item k of xp is xs[i]^k.
    mut xp = [($xs | each { 1.0 })]
    for k in 1..(2 * $degree) {
        $xp = ($xp | append [($xp | last | zip $xs | each {|e| $e.0 * $e.1 })])
    }
    let pow = $xp
    # Normal equations: a[p][q] = sum_i x_i^(p+q), b[p] = sum_i y_i x_i^p.
    let a = (0..$degree | each {|p| 0..$degree | each {|q| $pow | get ($p + $q) | math sum } })
    let b = (0..$degree | each {|p| $pow | get $p | zip $ys | each {|e| $e.0 * $e.1 } | math sum })
    solve $a $b | reverse # solve gives ascending powers
}

let xs = [0.0 1.0 2.0 3.0 4.0 5.0 6.0 7.0 8.0 9.0 10.0]
let ys = [1.0 6.0 17.0 34.0 57.0 86.0 121.0 162.0 209.0 262.0 321.0]
let s = (polyfit $xs $ys 2 | each {|c| $c | into string --decimals 1 })
print $"Coefficients \(High to Low\): [($s | str join ', ')]"
print $"Equation: ($s.0)x^2 + ($s.1)x + ($s.2)"
