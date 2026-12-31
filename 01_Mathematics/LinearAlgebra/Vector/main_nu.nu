# Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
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

def hypotenuse [leg: float, other_leg: float] {
    ($leg * $leg + $other_leg * $other_leg) | math sqrt
}

# a vector is a record of slope and length; angle, x and y are computed from them
def vx [v: record] { $v.length * (($v.slope | math arctan) | math sin) }
def vy [v: record] { $v.length * (($v.slope | math arctan) | math cos) }

def vadd [a: record, b: record] {
    let new_x = (vx $a) + (vx $b)
    let new_y = (vy $a) + (vy $b)
    {slope: ($new_y / $new_x), length: (hypotenuse $new_x $new_y)}
}

def vneg [a: record] { {slope: $a.slope, length: (-$a.length)} }

def vsub [a: record, b: record] { vadd $a (vneg $b) }

def vmul [a: record, scalar: float] { {slope: $a.slope, length: ($a.length * $scalar)} }

def vdiv [a: record, scalar: float] { vmul $a (1.0 / $scalar) }

def show [v: record] {
    print $"Vector\(slope=(fmt $v.slope), length=(fmt $v.length)\)"
}

let v1 = {slope: 1.0, length: 1.0}

print "Pretty print:"
show $v1
print ""

print "Addition:"
let v2 = (vadd $v1 $v1)
show $v2
print ""

print "Subtraction:"
show (vsub $v2 $v1)
print ""

print "Multiplication:"
show (vmul $v1 2.0)
print ""

print "Division:"
show (vdiv $v2 2.0)
