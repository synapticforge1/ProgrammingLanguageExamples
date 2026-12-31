# Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

const PI = 3.141592653589793

def normalize [angle: float, n: float] {
    mut a = $angle
    while $a <= (0.0 - $n) { $a = $a + $n }
    while $a >= $n { $a = $a - $n }
    $a
}

# unit 0 = degrees, 1 = gradians, 2 = mils, 3 = radians
def normal [unit: int, angle: float] {
    if $unit == 0 { normalize $angle 360.0 } else if $unit == 1 { normalize $angle 400.0 } else if $unit == 2 { normalize $angle 6400.0 } else { normalize $angle (2.0 * $PI) }
}

# one conversion per pair of units, the same formulas as main_py.py
def convert [from: int, to: int, a: float] {
    if $from == $to { $a } else if $from == 0 {
        if $to == 1 { $a * 10.0 / 9.0 } else if $to == 2 { $a * 160.0 / 9.0 } else { $a * $PI / 180.0 }
    } else if $from == 1 {
        if $to == 0 { $a * 9.0 / 10.0 } else if $to == 2 { $a * 16.0 } else { $a * $PI / 200.0 }
    } else if $from == 2 {
        if $to == 0 { $a * 9.0 / 160.0 } else if $to == 1 { $a / 16.0 } else { $a * $PI / 3200.0 }
    } else {
        if $to == 0 { $a * 180.0 / $PI } else if $to == 1 { $a * 200.0 / $PI } else { $a * 3200.0 / $PI }
    }
}

# Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
# double, its exact error e comes from Dekker's two-product (no fma needed).
def fmt [x: float] {
    let a = ($x | math abs)
    let p = $a * 10000.0
    let c = 134217729.0 * $a
    let ah = $c - ($c - $a)
    let al = $a - $ah
    let e = ($ah * 10000.0 - $p) + $al * 10000.0
    let r = ($p | math floor)
    let t = ($p - $r) - 0.5
    mut n = ($r | into int)
    if $t > 0.0 or ($t == 0.0 and $e > 0.0) {
        $n = $n + 1
    } else if $t == 0.0 and $e == 0.0 and ($n mod 2) == 1 {
        $n = $n + 1
    }
    let frac = ($n mod 10000 | into string | fill --alignment right --width 4 --character '0' | str trim --right --char '0')
    let frac = if ($frac | is-empty) { "0" } else { $frac }
    let sign = if $x < 0.0 { "-" } else { "" }
    $"($sign)($n // 10000).($frac)"
}

def pad [s: string] { $s | fill --alignment left --width 16 }

def main [] {
    let angles = [-2.0 -1.0 0.0 1.0 2.0 6.2831853 16.0 57.2957795 359.0 399.0 6399.0 1000000.0]
    let names = ["Degrees" "Gradians" "Mils" "Radians"]
    print $"(pad 'Angle')(pad 'Normalized')(pad 'Unit')(pad 'Degrees')(pad 'Gradians')(pad 'Mils')Radians"
    for angle in $angles {
        for i in 0..3 {
            let n = (normal $i $angle)
            let cells = (0..3 | each {|j| fmt (convert $i $j $n) })
            print $"(pad (fmt $angle))(pad (fmt $n))(pad ($names | get $i))(pad ($cells | get 0))(pad ($cells | get 1))(pad ($cells | get 2))($cells | get 3)"
        }
    }
}
