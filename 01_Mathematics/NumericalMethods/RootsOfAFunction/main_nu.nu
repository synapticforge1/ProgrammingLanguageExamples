# Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def f [x: float] { $x * $x * $x - 3 * $x * $x + 2 * $x }

# x with six decimals and an exponent of at least two digits, like Python's {x:e}
def exp [x: float] {
    mut m = $x | math abs
    mut e = 0
    while $m >= 10.0 { $m = $m / 10.0; $e += 1 }
    while $m > 0.0 and $m < 1.0 { $m = $m * 10.0; $e -= 1 }
    mut digits = $m * 1000000.0 | math round
    if $digits >= 10000000 { $digits = 1000000; $e += 1 } # 9.9999996 rounds up to 10
    let t = $digits | into int | into string | fill --alignment right --character '0' --width 7
    let sign = if $x < 0.0 { "-" } else { "" }
    let esign = if $e < 0 { "-" } else { "+" }
    let ex = $e | math abs | into string | fill --alignment right --character '0' --width 2
    $"($sign)($t | str substring 0..0).($t | str substring 1..6)e($esign)($ex)"
}

let step = 0.001 # Smaller step values produce more accurate and precise results
let start = -1.0
let stop = 3.0

mut sign = (f $start) > 0

mut x = $start
while $x <= $stop {
    # Note (Nu 0.118): floats within 2.2e-16 of each other compare as equal (1e-16 == 0 is true), so a value that close to 0
    # would pass for an exact root; only the sign and the zero matter here, so the value is scaled up first.
    let value = (f $x) * 1e100

    if $value == 0 {
        # We hit a root
        print $"Root found at (exp $x)"
    } else if ($value > 0) != $sign {
        # We passed a root
        print $"Root found near (exp $x)"
    }

    # Update our sign
    $sign = $value > 0

    $x += $step
}
