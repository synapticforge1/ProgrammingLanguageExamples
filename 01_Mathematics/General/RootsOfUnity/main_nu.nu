# Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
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

def unity_roots [n: int] {
    1..<$n | each {|k|
        let a = ($k * 2) * 3.141592653589793 / $n
        let r = (if (($a | math cos) | math abs) < 1e-6 { 0.0 } else { $a | math cos })
        let i = (if (($a | math sin) | math abs) < 1e-6 { 0.0 } else { $a | math sin })
        if $i == 0.0 {
            fmt $r
        } else if $r == 0.0 {
            $"(fmt $i)i"
        } else {
            $"(fmt $r) + (fmt $i)i"
        }
    }
}

for n in 1..5 {
    let parts = (["1"] ++ (if $n > 1 { unity_roots $n } else { [] }))
    print $"[($parts | str join ', ')]"
}
