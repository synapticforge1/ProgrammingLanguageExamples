# Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# each value rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14
# digits before the point, round that, scale back (assumes 1e-9 < |x| < 1e14, where the scale is an exact power of ten);
# Nu prints a float in the shortest form, without ".0" on a whole number, so that is added
def fmt [x: float] {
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

# Nu closures cannot change outer variables, so the Johnson-Trotter state (permutation p, inverse q, directions d,
# sign, the permutations and their signs) is a record passed down and returned by each call of permute
def permute [k: int, n: int, st: record] {
    if $k >= $n {
        return ($st | upsert perms ($st.perms | append [$st.p]) | upsert signs ($st.signs | append $st.sign) | upsert sign (-1 * $st.sign))
    }
    mut s = (permute ($k + 1) $n $st)
    for _ in 0..<$k {
        let qk = ($s.q | get $k)
        let dk = ($s.d | get $k)
        let z = ($s.p | get ($qk + $dk))
        $s.p = ($s.p | update $qk $z | update ($qk + $dk) $k)
        $s.q = ($s.q | update $z $qk | update $k ($qk + $dk))
        $s = (permute ($k + 1) $n $s)
    }
    $s | upsert d ($s.d | update $k (-1 * ($s.d | get $k)))
}

def johnson_trotter [n: int] {
    let idx = (0..<$n | each {|i| $i })
    permute 0 $n { p: $idx, q: $idx, d: ($idx | each {|i| -1 }), sign: 1, perms: [], signs: [] }
}

def determinant [m: list] {
    let jt = (johnson_trotter ($m | length))
    mut sum = 0.0
    for i in 0..<($jt.perms | length) {
        let sigma = ($jt.perms | get $i)
        mut prod = 1.0
        for j in 0..<($sigma | length) {
            $prod = $prod * ($m | get $j | get ($sigma | get $j))
        }
        $sum = $sum + (($jt.signs | get $i) * $prod)
    }
    $sum
}

def cramer [m: list, d: list] {
    let divisor = (determinant $m)
    let n = ($m | length)
    0..<$n | each {|i|
        let num = (0..<$n | each {|j| ($m | get $j | update $i ($d | get $j)) })
        (determinant $num) / $divisor
    }
}

let m = [[2.0 -1.0 5.0 1.0] [3.0 2.0 2.0 -6.0] [1.0 3.0 3.0 -1.0] [5.0 -2.0 -3.0 3.0]]
let d = [-3.0 -32.0 -47.0 49.0]
let r = (cramer $m $d)
print $"w = (fmt ($r | get 0)), x = (fmt ($r | get 1)), y = (fmt ($r | get 2)), z = (fmt ($r | get 3))"
