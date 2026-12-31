# Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# x (0 < x < 1e14) rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has
# 14 digits before the point, round that, scale back (from 1e-9 up the scale is an exact power of ten)
def round14 [x: float] {
    mut s = 1.0
    while ($x * $s) < 1e13 { $s = $s * 10.0 }
    while ($x * $s) >= 1e14 { $s = $s / 10.0 }
    let v = $x * $s
    let n = ($v | math floor)
    let d = $v - $n
    if $d > 0.5 or ($d == 0.5 and ($n mod 2) == 1) { ($n + 1) / $s } else { $n / $s }
}

# a number written like Python's repr: ".0" on a whole number; Nu never prints an exponent, so one is added below 0.0001
def num [x: float] {
    if $x == 0.0 { return "0.0" }
    let sign = (if $x < 0.0 { "-" } else { "" })
    let a = (round14 ($x | math abs))
    if $a < 0.0001 {
        mut s = 10.0
        mut e = 1
        while (round14 ($a * $s)) < 1.0 {
            $s = $s * 10.0
            $e = $e + 1
        }
        let m = (round14 ($a * $s) | into string)
        return $"($sign)($m)e-($e | fill --alignment right --character '0' --width 2)"
    }
    let t = ($a | into string)
    if ($t | str contains ".") { $"($sign)($t)" } else { $"($sign)($t).0" }
}

# a complex number is a record {r, i}
def complex-str [z: record] {
    if $z.i == 0.0 {
        num $z.r
    } else if $z.r == 0.0 {
        $"(num $z.i)i"
    } else {
        $"(num $z.r) + (num $z.i)i"
    }
}

# the two roots as text: "X1,2 = ..." for a double root
def quadratic-roots [a: float, b: float, c: float] {
    let a2 = $a + $a
    let d = $b * $b - 4.0 * $a * $c  # discriminant
    if $d < 0.0 {
        let r = (0.0 - $b) / $a2
        let i = ((0.0 - $d) | math sqrt) / $a2
        $"X1 = (complex-str {r: $r, i: $i}), X2 = (complex-str {r: $r, i: (0.0 - $i)})"
    } else {
        # avoid calculating -b +/- sqrt(d), to avoid any
        # subtractive cancellation when it is near zero.
        let sd = ($d | math sqrt)
        let r = (if $b < 0.0 { ($sd - $b) / $a2 } else { (0.0 - $b - $sd) / $a2 })
        let r2 = $c / ($a * $r)
        if $r == $r2 { $"X1,2 = (num $r)" } else { $"X1 = (num $r), X2 = (num $r2)" }
    }
}

let equations = [
    [1.0 22.0 -1323.0]         # two distinct real roots
    [6.0 -23.0 20.0]           # with a != 1.0
    [1.0 -1000000000.0 1.0]    # with one root near zero
    [1.0 2.0 1.0]              # one real root (double root)
    [1.0 0.0 1.0]              # two imaginary roots
    [1.0 1.0 1.0]              # two complex roots
]

for eq in $equations {
    let a = $eq.0
    let b = $eq.1
    let c = $eq.2
    print $"Equation\((num $a), (num $b), (num $c)\)"
    print (quadratic-roots $a $b $c)
}
