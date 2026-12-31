# Rosetta Code: Numeric error propagation - https://rosettacode.org/wiki/Numeric_error_propagation
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# An uncertain number is a record {value, delta}; the *-c commands take a plain number as the second operand.

def i-make [value: float, delta: float] { {value: $value, delta: ($delta | math abs)} }

def i-reciprocal [a: record] { i-make (1.0 / $a.value) ($a.delta / ($a.value * $a.value)) }
def i-neg [a: record] { i-make (-1.0 * $a.value) $a.delta }
def i-add [a: record, b: record] { i-make ($a.value + $b.value) ((($a.delta * $a.delta) + ($b.delta * $b.delta)) | math sqrt) }
def i-add-c [a: record, c: float] { i-make ($a.value + $c) $a.delta }
def i-sub [a: record, b: record] { i-add $a (i-neg $b) }
def i-sub-c [a: record, c: float] { i-add-c $a (-1.0 * $c) }

def i-mul [a: record, b: record] {
    let f = $a.value * $b.value
    let p = $a.delta / $a.value
    let q = $b.delta / $b.value
    i-make $f ($f * ((($p * $p) + ($q * $q)) | math sqrt))
}
def i-mul-c [a: record, c: float] { i-make ($a.value * $c) ($a.delta * $c) }
def i-div [a: record, b: record] { i-mul $a (i-reciprocal $b) }
def i-div-c [a: record, c: float] { i-make ($a.value / $c) ($a.delta / $c) }

def i-pow [a: record, c: float] {
    let f = $a.value ** $c
    i-make $f ($f * $c * ($a.delta / $a.value))
}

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

def i-str [a: record] {
    $"I\(value=(fmt $a.value), delta=(fmt $a.delta)\)"
}

def distance [p1: list, p2: list] {
    let dx = i-sub ($p1 | get 0) ($p2 | get 0)
    let dy = i-sub ($p1 | get 1) ($p2 | get 1)
    i-pow (i-add (i-pow $dx 2.0) (i-pow $dy 2.0)) 0.5
}

let x1 = i-make 100.0 1.1
let x2 = i-make 200.0 2.2
let y1 = i-make 50.0 1.2
let y2 = i-make 100.0 2.3

let p1 = [$x1 $y1]
let p2 = [$x2 $y2]
print "Distance between points"
print $"  p1: \((i-str $x1), (i-str $y1)\)"
print $"  and p2: \((i-str $x2), (i-str $y2)\)"
print $"  = (i-str (distance $p1 $p2))"
