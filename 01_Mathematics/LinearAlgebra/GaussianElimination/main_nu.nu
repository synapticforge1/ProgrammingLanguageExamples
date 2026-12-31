# Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The matrix is a flat list of 36 numbers (row i, column j at i * 6 + j) because Nu has no nested mutable arrays; the unused permutation sign d is left out.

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

# Lower Upper Decomposition and Back Substitution in one function: returns x, or an empty list for a singular matrix
def solve [a0: list, b0: list] {
    let n = 6
    mut a = $a0
    mut b = $b0
    mut vv = []
    mut idx = []
    for i in 0..<$n {
        mut max = 0.0
        for j in 0..<$n {
            let temp = ($a | get ($i * $n + $j) | math abs)
            if $temp > $max { $max = $temp }
        }
        if $max == 0.0 { return [] }
        $vv = ($vv | append (1.0 / $max))
        $idx = ($idx | append 0)
    }
    let tiny = 1e-20
    mut i = 0
    loop {
        for j in 0..<$i {
            mut sum = ($a | get ($j * $n + $i))
            for k in 0..<$j {
                $sum = $sum - (($a | get ($j * $n + $k)) * ($a | get ($k * $n + $i)))
            }
            $a = ($a | update ($j * $n + $i) $sum)
        }
        mut jmax = 0
        mut max = 0.0
        for j in $i..<$n {
            mut sum = ($a | get ($j * $n + $i))
            for k in 0..<$i {
                $sum = $sum - (($a | get ($j * $n + $k)) * ($a | get ($k * $n + $i)))
            }
            $a = ($a | update ($j * $n + $i) $sum)
            let temp = ($vv | get $j) * ($sum | math abs)
            if $temp >= $max {
                $max = $temp
                $jmax = $j
            }
        }
        if $i <= $jmax {
            for j in 0..<$n {
                let temp = ($a | get ($jmax * $n + $j))
                $a = ($a | update ($jmax * $n + $j) ($a | get ($i * $n + $j)))
                $a = ($a | update ($i * $n + $j) $temp)
            }
            $vv = ($vv | update $jmax ($vv | get $i))
        }
        $idx = ($idx | update $i $jmax)
        if $i == $n - 1 { break }
        mut temp = ($a | get ($i * $n + $i))
        if $temp == 0.0 {
            $temp = $tiny
            $a = ($a | update ($i * $n + $i) $temp)
        }
        $temp = 1.0 / $temp
        for j in ($i + 1)..<$n {
            $a = ($a | update ($j * $n + $i) (($a | get ($j * $n + $i)) * $temp))
        }
        $i = $i + 1
    }
    mut ii = -1
    for i in 0..<$n {
        let ix = ($idx | get $i)
        mut sum = ($b | get $ix)
        $b = ($b | update $ix ($b | get $i))
        if $ii > -1 {
            for j in $ii..<$i {
                $sum = $sum - (($a | get ($i * $n + $j)) * ($b | get $j))
            }
        } else if $sum != 0.0 {
            $ii = $i
        }
        $b = ($b | update $i $sum)
    }
    # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
    for i in (0..($n - 1) | reverse) {
        mut sum = ($b | get $i)
        for j in ($i + 1)..<$n {
            $sum = $sum - (($a | get ($i * $n + $j)) * ($b | get $j))
        }
        $b = ($b | update $i ($sum / ($a | get ($i * $n + $i))))
    }
    $b
}

let a = [
    1.00 0.00 0.00 0.00 0.00 0.00
    1.00 0.63 0.39 0.25 0.16 0.10
    1.00 1.26 1.58 1.98 2.49 3.13
    1.00 1.88 3.55 6.70 12.62 23.80
    1.00 2.51 6.32 15.88 39.90 100.28
    1.00 3.14 9.87 31.01 97.41 306.02
]
let b = [-0.01 0.61 0.91 0.99 0.60 0.02]
let x = (solve $a $b)
if ($x | length) > 0 {
    print $"[($x | each {|v| fmt $v } | str join ', ')]"
}
