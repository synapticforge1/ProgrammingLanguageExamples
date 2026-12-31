# Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# each value rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14
# digits before the point, round that, scale back (assumes 1e-9 < x < 1e14, where the scale is an exact power of ten);
# a whole result prints without ".0"
def g14 [x: float] {
    mut s = 1.0
    while ($x * $s) < 1e13 { $s = $s * 10.0 }
    while ($x * $s) >= 1e14 { $s = $s / 10.0 }
    let v = $x * $s
    mut n = ($v | math floor)
    let d = $v - $n
    if $d > 0.5 or ($d == 0.5 and ($n mod 2) == 1) { $n = $n + 1 }
    let r = $n / $s
    if $r == ($r | math floor) { $r | into int | into string } else { $r | into string }
}

let pi = 3.141592653589793
let rad = $pi / 4.0
let deg = 45.0
let radians = {|d| $d * ($pi / 180.0) }
let degrees = {|r| $r * (180.0 / $pi) }
print $"Sine: (g14 ($rad | math sin)) (g14 (do $radians $deg | math sin))"
print $"Cosine: (g14 ($rad | math cos)) (g14 (do $radians $deg | math cos))"
print $"Tangent: (g14 ($rad | math tan)) (g14 (do $radians $deg | math tan))"
let arcsine = ($rad | math sin | math arcsin)
print $"Arcsine: (g14 $arcsine) (g14 (do $degrees $arcsine))"
let arccosine = ($rad | math cos | math arccos)
print $"Arccosine: (g14 $arccosine) (g14 (do $degrees $arccosine))"
let arctangent = ($rad | math tan | math arctan)
print $"Arctangent: (g14 $arctangent) (g14 (do $degrees $arctangent))"
