# Rosetta Code: Steffensen's method - https://rosettacode.org/wiki/Steffensen's_method
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# Aitken's extrapolation
def aitken [f: closure, p0: float] {
    let p1 = do $f $p0
    let p2 = do $f $p1
    # Note (Nu 0.118): a float division by zero is an error, not inf or NaN as elsewhere, so it is caught and gives NaN (no answer).
    try { $p0 - ($p1 - $p0) ** 2 / ($p2 - 2 * $p1 + $p0) } catch { NaN }
}

# Steffensen's method using Aitken
def steffensen_aitken [f: closure, pinit: float, tol: float, maxiter: int] {
    mut p0 = $pinit
    mut p = aitken $f $p0
    mut iter = 1
    while ($p - $p0 | math abs) > $tol and $iter < $maxiter {
        $p0 = $p
        $p = aitken $f $p0
        $iter += 1
    }
    if ($p - $p0 | math abs) > $tol { NaN } else { $p }
}

# deCasteljau function
def de_casteljau [c0: float, c1: float, c2: float, t: float] {
    let s = 1.0 - $t
    $s * ($s * $c0 + $t * $c1) + $t * ($s * $c1 + $t * $c2)
}

def x_convex_left_parabola [t: float] { de_casteljau 2.0 (-8.0) 2.0 $t }
def y_convex_right_parabola [t: float] { de_casteljau 1.0 2.0 3.0 $t }
def implicit_equation [x: float, y: float] { 5 * $x ** 2 + $y - 5 }

let f = {|t| (implicit_equation (x_convex_left_parabola $t) (y_convex_right_parabola $t)) + $t }

let tol = 0.00000001
for i in 0..10 {
    let t0 = $i * 0.1
    let t = steffensen_aitken $f $t0 $tol 1000
    let answer = if $t != $t { # only NaN differs from itself
        "no answer"
    } else {
        let x = x_convex_left_parabola $t
        let y = y_convex_right_parabola $t
        if (implicit_equation $x $y | math abs) <= $tol {
            $"intersection at \(($x | into string --decimals 10), ($y | into string --decimals 10)\)"
        } else {
            "spurious solution"
        }
    }
    print $"t0 = ($t0 | into string --decimals 1) : ($answer)"
}
