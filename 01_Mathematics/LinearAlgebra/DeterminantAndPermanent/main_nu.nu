# Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu cannot change a variable from a closure, so the Johnson-Trotter state travels in a record that permute returns;
# Nu prints a whole float without ".0", so fmt adds it, as Python prints a float.

def fmt [x: float] {
    let t = ($x | into string)
    if ($t | str contains ".") or ($t | str contains "e") { $t } else { $"($t).0" }
}

def permute [k: int, n: int, st: record] {
    if $k >= $n {
        return ($st
            | update perms ($st.perms | append [$st.p])
            | update signs ($st.signs | append $st.sign)
            | update sign (-1 * $st.sign))
    }
    mut s = (permute ($k + 1) $n $st)
    if $k > 0 {
        for _ in 1..$k {
            let qk = ($s.q | get $k)
            let dk = ($s.d | get $k)
            let z = ($s.p | get ($qk + $dk))
            $s.p = ($s.p | update $qk $z | update ($qk + $dk) $k)
            $s.q = ($s.q | update $z $qk | update $k ($qk + $dk))
            $s = (permute ($k + 1) $n $s)
        }
    }
    $s.d = ($s.d | update $k (-1 * ($s.d | get $k)))
    $s
}

def johnson_trotter [n: int] {
    let ids = (0..<$n | each {|i| $i })
    permute 0 $n {p: $ids, q: $ids, d: ($ids | each {|i| -1 }), sign: 1, perms: [], signs: []}
}

def term [m: list, sigma: list] {
    mut prod = 1.0
    for j in 0..<($sigma | length) {
        $prod = $prod * ($m | get $j | get ($sigma | get $j))
    }
    $prod
}

def determinant [m: list] {
    let t = (johnson_trotter ($m | length))
    mut sum = 0.0
    for i in 0..<($t.perms | length) {
        $sum = $sum + (($t.signs | get $i) * (term $m ($t.perms | get $i)))
    }
    $sum
}

def permanent [m: list] {
    let t = (johnson_trotter ($m | length))
    mut sum = 0.0
    for sigma in $t.perms {
        $sum = $sum + (term $m $sigma)
    }
    $sum
}

let matrices = [
    [[1.0]]
    [[1.0 2.0] [3.0 4.0]]
    [[2.0 9.0 4.0] [7.0 5.0 3.0] [6.0 1.0 8.0]]
    [[1.0 2.0 3.0 4.0] [4.0 5.0 6.0 7.0] [7.0 8.0 9.0 10.0] [10.0 11.0 12.0 13.0]]
]
for m in $matrices {
    print $"m($m | length) -> "
    print $"  determinant = (fmt (determinant $m))"
    print $"  permanent   = (fmt (permanent $m))\n"
}
