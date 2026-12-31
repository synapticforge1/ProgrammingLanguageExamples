# Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
# Transliterated from main_v.v (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# One-sided Jacobi method, needs m >= n. Matrices are flat lists (row i, column j at i * n + j). Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it).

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

# rows of a flat m x n matrix as "[a, b]" lines
def rows_text [a: list, m: int, n: int] {
    0..<$m | each {|i|
        let r = (0..<$n | each {|j| fmt ($a | get ($i * $n + $j)) })
        $"[($r | str join ', ')]"
    }
}

# a = u * diag(sigma) * vt; returns {u: (m x n), sigma: list, vt: (n x n)}
def svd [a: list, m: int, n: int] {
    mut w = $a
    mut v = (0..<($n * $n) | each {|k| if ($k // $n) == ($k mod $n) { 1.0 } else { 0.0 } })
    for sweep in 0..<100 {
        mut off = 0.0
        for p in 0..<($n - 1) {
            for q in ($p + 1)..<$n {
                mut alpha = 0.0
                mut beta = 0.0
                mut gamma = 0.0
                for i in 0..<$m {
                    let wp = ($w | get ($i * $n + $p))
                    let wq = ($w | get ($i * $n + $q))
                    $alpha = $alpha + $wp * $wp
                    $beta = $beta + $wq * $wq
                    $gamma = $gamma + $wp * $wq
                }
                let ag = ($gamma | math abs)
                if $ag > $off { $off = $ag }
                if not ($alpha == 0.0 or $beta == 0.0 or $ag <= 1e-14 * (($alpha * $beta) | math sqrt)) {
                    let zeta = ($beta - $alpha) / (2.0 * $gamma)
                    let tt = 1.0 / (($zeta | math abs) + ((1.0 + $zeta * $zeta) | math sqrt))
                    let t = if $zeta < 0 { -$tt } else { $tt }
                    let c = 1.0 / ((1.0 + $t * $t) | math sqrt)
                    let s = $c * $t
                    for i in 0..<$m {
                        let wp = ($w | get ($i * $n + $p))
                        let wq = ($w | get ($i * $n + $q))
                        $w = ($w | update ($i * $n + $p) ($c * $wp - $s * $wq) | update ($i * $n + $q) ($s * $wp + $c * $wq))
                    }
                    for i in 0..<$n {
                        let vp = ($v | get ($i * $n + $p))
                        let vq = ($v | get ($i * $n + $q))
                        $v = ($v | update ($i * $n + $p) ($c * $vp - $s * $vq) | update ($i * $n + $q) ($s * $vp + $c * $vq))
                    }
                }
            }
        }
        if $off < 1e-13 { break }
    }
    let wf = $w
    let sg = (0..<$n | each {|j|
        let col = (0..<$m | each {|i| ($wf | get ($i * $n + $j)) })
        ($col | each {|x| $x * $x } | reduce --fold 0.0 {|it, acc| $acc + $it } | math sqrt)
    })
    # order of the columns by singular value, descending (insertion sort, stable)
    mut order = []
    for j in 0..<$n {
        mut k = ($order | length)
        while $k > 0 and (($sg | get ($order | get ($k - 1))) < ($sg | get $j)) { $k = $k - 1 }
        $order = ($order | insert $k $j)
    }
    mut u = (0..<($m * $n) | each {|k| 0.0 })
    mut vt = (0..<($n * $n) | each {|k| 0.0 })
    mut sigma = []
    for nj in 0..<$n {
        let oj = ($order | get $nj)
        let s = ($sg | get $oj)
        $sigma = ($sigma | append $s)
        for i in 0..<$m {
            let x = if $s > 0.0 { ($w | get ($i * $n + $oj)) / $s } else { 0.0 }
            $u = ($u | update ($i * $n + $nj) $x)
        }
        for i in 0..<$n {
            $vt = ($vt | update ($nj * $n + $i) ($v | get ($i * $n + $oj)))
        }
    }
    for j in 0..<$n {
        mut first = 0.0
        for i in 0..<$m {
            let x = ($u | get ($i * $n + $j))
            if $first == 0.0 and ($x | math abs) > 1e-9 { $first = $x }
        }
        if $first < 0.0 {
            for i in 0..<$m {
                $u = ($u | update ($i * $n + $j) (-1.0 * ($u | get ($i * $n + $j))))
            }
            for i in 0..<$n {
                $vt = ($vt | update ($j * $n + $i) (-1.0 * ($vt | get ($j * $n + $i))))
            }
        }
    }
    {u: $u, sigma: $sigma, vt: $vt}
}

let data = [
    {m: 2, n: 2, a: [3.0, 0.0, 4.0, 5.0]},
    {m: 3, n: 2, a: [1.0, 2.0, 4.0, 5.0, 5.0, 3.0]},
]
for idx in 0..<($data | length) {
    let d = ($data | get $idx)
    let m = $d.m
    let n = $d.n
    let a = $d.a
    let r = (svd $a $m $n)
    if $idx > 0 { print "" }
    print $"A \(($m) x ($n)):"
    rows_text $a $m $n | each {|l| print $l } | ignore
    print "\nU Factor:"
    rows_text $r.u $m $n | each {|l| print $l } | ignore
    print "\nSingular Values:"
    rows_text $r.sigma 1 $n | each {|l| print $l } | ignore
    print "\nVT Factor:"
    rows_text $r.vt $n $n | each {|l| print $l } | ignore
    mut err = 0.0
    for i in 0..<$m {
        for j in 0..<$n {
            mut sum = 0.0
            for k in 0..<$n {
                $sum = $sum + ($r.u | get ($i * $n + $k)) * ($r.sigma | get $k) * ($r.vt | get ($k * $n + $j))
            }
            let e = (($sum - ($a | get ($i * $n + $j))) | math abs)
            if $e > $err { $err = $e }
        }
    }
    print $"\nU * Sigma * VT reproduces A: (if $err < 1e-12 { 'yes' } else { 'no' })"
}
