# Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# 14 significant digits (D74), an exact tie going to the even digit, in the form of Python's repr: scale by a power of ten
# (exact up to 1e22) so the value has 14 digits before the point, round that to an integer, then place the point by hand
# (Nu prints a float in the shortest form only, and "format number" has no precision)
def zeros [n: int] {
    0..<$n | each { "0" } | str join ""
}

def fmt [x: float] {
    let a = ($x | math abs)
    mut k = 0
    mut s = 1.0
    while ($a * $s) < 1e13 { $s = $s * 10.0; $k = $k + 1 }
    while ($a * $s) >= 1e14 { $s = $s / 10.0; $k = $k - 1 }
    let v = $a * $s
    mut n = ($v | math floor)
    let d = $v - $n
    if $d > 0.5 or ($d == 0.5 and ($n mod 2) == 1) { $n = $n + 1 }
    let e = 13 - $k
    let ds = (($n | into int | into string) | str trim --right --char '0')
    let len = ($ds | str length)
    let sign = (if $x < 0 { "-" } else { "" })
    let ae = ($e | math abs)
    if $e < -4 or $e >= 16 {
        let m = (if $len > 1 { ($ds | str substring 0..<1) + "." + ($ds | str substring 1..) } else { $ds })
        $sign + $m + "e" + (if $e < 0 { "-" } else { "+" }) + (if $ae < 10 { "0" } else { "" }) + ($ae | into string)
    } else if $e < 0 {
        $sign + "0." + (zeros ($ae - 1)) + $ds
    } else if $len <= ($e + 1) {
        $sign + $ds + (zeros ($e + 1 - $len)) + ".0"
    } else {
        $sign + ($ds | str substring 0..<($e + 1)) + "." + ($ds | str substring ($e + 1)..)
    }
}

mut old_phi = 1.0
mut phi = 1.0
mut iters = 0
let limit = 1e-5
loop {
    $phi = 1.0 + 1.0 / $old_phi
    $iters = $iters + 1
    if ($phi - $old_phi | math abs) <= $limit { break }
    $old_phi = $phi
}
print $"Final value of phi : (fmt $phi)"
let actual_phi = (1.0 + (5.0 | math sqrt)) / 2.0
print $"Number of iterations : ($iters)"
print ("Error (approx) : " + (fmt ($phi - $actual_phi)))
