# Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Prints the lines of main_py.py; the "relative error" is the absolute one: y minus the exact solution.
def rk4 [f: closure, x0: float, y0: float, x1: float, n: int] {
    let h = ($x1 - $x0) / $n
    mut x = $x0
    mut y = $y0
    mut points = [{x: $x, y: $y}]

    for i in 1..$n {
        let k1 = $h * (do $f $x $y)
        let k2 = $h * (do $f ($x + 0.5 * $h) ($y + 0.5 * $k1))
        let k3 = $h * (do $f ($x + 0.5 * $h) ($y + 0.5 * $k2))
        let k4 = $h * (do $f ($x + $h) ($y + $k3))
        $x = $x0 + $i * $h
        $y = $y + ($k1 + $k2 + $k2 + $k3 + $k3 + $k4) / 6
        $points = ($points | append {x: $x, y: $y})
    }
    $points
}

def f [x: float, y: float] {
    $x * ($y | math sqrt)
}

# "%*.*f": fixed decimals, right-aligned
def fixed [x: float, width: int, decimals: int] {
    $x | into string --decimals $decimals | fill --alignment right --width $width
}

# "%+12.4e": Nu has no exponent format, so scale the value to one digit before the point and count the steps
def exponential [x: float] {
    mut m = $x | math abs
    mut e = 0
    while $m != 0 and $m < 1 { $m = $m * 10; $e = $e - 1 }
    while $m >= 10 { $m = $m / 10; $e = $e + 1 }
    mut digits = $m | into string --decimals 4
    if ($digits | str starts-with "10.") { $digits = "1.0000"; $e = $e + 1 }  # 9.99999 rounds up
    let sign = if $x < 0 { "-" } else { "+" }
    let e_sign = if $e < 0 { "-" } else { "+" }
    let e_digits = $e | math abs | into string | fill --alignment right --character "0" --width 2
    $"($sign)($digits)e($e_sign)($e_digits)" | fill --alignment right --width 12
}

let points = rk4 {|x, y| f $x $y } 0.0 1.0 10.0 100

for p in ($points | every 10) {
    let relative_error = $p.y - (4 + $p.x * $p.x) ** 2 / 16
    print $"y\((fixed $p.x 4 1)\) =(fixed $p.y 10 5) \(relative error:(exponential $relative_error)\)"
}
