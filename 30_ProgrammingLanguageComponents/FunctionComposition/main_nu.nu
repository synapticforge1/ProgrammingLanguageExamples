# Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# compose: right to left function composition, returns a closure over g and f
def compose [g: closure, f: closure] {
    {|x| do $g (do $f $x) }
}

# each value rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14
# digits before the point, round that, scale back (assumes 1e-9 < x < 1e14, where the scale is an exact power of ten)
def r14 [x: float] {
    mut s = 1.0
    while ($x * $s) < 1e13 { $s = $s * 10.0 }
    while ($x * $s) >= 1e14 { $s = $s / 10.0 }
    let v = $x * $s
    mut n = ($v | math floor)
    let d = $v - $n
    if $d > 0.5 or ($d == 0.5 and ($n mod 2) == 1) { $n = $n + 1 }
    $n / $s
}

let fs = [
    (compose {|x| $x | math sin } {|x| $x | math arcsin })
    (compose {|x| $x | math cos } {|x| $x | math arccos })
    (compose {|x| $x ** 3.0 } {|x| $x ** (1.0 / 3.0) })
]
let r = ($fs | each {|f| r14 (do $f 0.5) | into string })
print $"[($r | str join ', ')]"
