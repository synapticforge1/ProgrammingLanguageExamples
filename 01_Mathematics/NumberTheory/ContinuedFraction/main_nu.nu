# Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The shared output has 50 decimals, so the fraction is held exactly as P/Q in a small big-number type (128 limbs of 9 decimal digits): backward loop P, Q = b*Q, a*Q + P (temp = b / (a + temp)), then the 50 digits by long division with repeated subtraction, rounded half to even.
# Nu cannot pass a def as a value, so the three coefficient functions are chosen by name in coef.

const BASE = 1000000000
const N = 128

def from-int [v: int] {
    [$v] | append (0..<127 | each { 0 })
}

def mul-small [x: list<int>, k: int] {
    mut r = []
    mut c = 0
    for v in $x {
        let t = $v * $k + $c
        $r = ($r | append ($t mod $BASE))
        $c = $t // $BASE
    }
    $r
}

def add-big [x: list<int>, y: list<int>] {
    mut r = []
    mut c = 0
    for pair in ($x | zip $y) {
        let t = $pair.0 + $pair.1 + $c
        $r = ($r | append ($t mod $BASE))
        $c = $t // $BASE
    }
    $r
}

def cmp-big [x: list<int>, y: list<int>] {
    mut res = 0
    for pair in ($x | reverse | zip ($y | reverse)) {
        if $res == 0 and $pair.0 != $pair.1 {
            $res = (if $pair.0 < $pair.1 { -1 } else { 1 })
        }
    }
    $res
}

def sub-big [x: list<int>, y: list<int>] {
    mut r = []
    mut borrow = 0
    for pair in ($x | zip $y) {
        mut v = $pair.0 - $pair.1 - $borrow
        if $v < 0 {
            $v = $v + $BASE
            $borrow = 1
        } else {
            $borrow = 0
        }
        $r = ($r | append $v)
    }
    $r
}

# [a, b] of the continued fraction for n (n = 0 gives a0)
def coef [kind: string, n: int] {
    if $kind == "sqrt2" {
        if $n > 0 { [2 1] } else { [1 1] }
    } else if $kind == "napier" {
        [(if $n > 0 { $n } else { 2 }) (if $n > 1 { $n - 1 } else { 1 })]
    } else {
        [(if $n > 0 { 6 } else { 3 }) ((2 * $n - 1) * (2 * $n - 1))]
    }
}

def calc [kind: string, n: int] {
    mut p = (from-int 0)
    mut q = (from-int 1)
    # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
    for ni in (1..$n | reverse) {
        let c = (coef $kind $ni)
        let np = (mul-small $q $c.1)
        $q = (add-big (mul-small $q $c.0) $p)
        $p = $np
    }
    mut r = (add-big (mul-small $q (coef $kind 0).0) $p)
    mut digits = []
    for k in 0..50 {
        if $k > 0 { $r = (mul-small $r 10) }
        mut dg = 0
        while (cmp-big $r $q) >= 0 {
            $r = (sub-big $r $q)
            $dg += 1
        }
        $digits = ($digits | append $dg)
    }
    let c = (cmp-big (mul-small $r 2) $q)
    if $c > 0 or ($c == 0 and ($digits | get 50) mod 2 == 1) {
        mut carry = true
        for k in (0..50 | reverse) {
            if $carry {
                let d = (($digits | get $k) + 1)
                if $d < 10 {
                    $digits = ($digits | update $k $d)
                    $carry = false
                } else {
                    $digits = ($digits | update $k 0)
                }
            }
        }
    }
    $"($digits | get 0)." + ($digits | skip 1 | str join "")
}

print ("sqrt(2) ~ " + (calc "sqrt2" 200))
print ("e       ~ " + (calc "napier" 200))
print ("pi      ~ " + (calc "pi" 200))
