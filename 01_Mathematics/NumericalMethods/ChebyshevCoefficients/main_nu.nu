# Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The last column checks |approx - func(x)| < 1e-12: the digits of the difference itself (up to 4.7e-13) depend on the rounding of the math library (D74).

const PI = 3.141592653589793

def test_func [x: float] { $x | math cos }

def mapper [x: float, min_x: float, max_x: float, min_to: float, max_to: float] {
    ($x - $min_x) / ($max_x - $min_x) * ($max_to - $min_to) + $min_to
}

def cheb_coef [n: int, min: float, max: float] {
    mut coef = (0..<$n | each { 0.0 })
    for i in 0..<$n {
        # Nodes are calculated on the interval [-1, 1] then mapped to [min, max]
        let node = ($PI * ($i + 0.5) / $n | math cos)
        let f = (test_func (mapper $node (-1.0) 1.0 $min $max)) * 2 / $n
        for j in 0..<$n {
            $coef = ($coef | update $j (($coef | get $j) + $f * ($PI * $j * ($i + 0.5) / $n | math cos)))
        }
    }
    $coef
}

def cheb_approx [x: float, n: int, min: float, max: float, coef: list<float>] {
    let x_mapped = (mapper $x $min $max (-1.0) 1.0)
    if $n == 0 { return 0.0 }
    if $n == 1 { return (($coef | get 0) / 2) }

    mut p0 = 1.0          # T_0(x)
    mut p1 = $x_mapped    # T_1(x)
    mut res = ($coef | get 0) / 2 + ($coef | get 1) * $p1

    let two_x = 2 * $x_mapped
    for i in 2..<$n {
        let p2 = $two_x * $p1 - $p0
        $res = $res + ($coef | get $i) * $p2
        $p0 = $p1
        $p1 = $p2
    }
    $res
}

let n = 10
let min = 0.0
let max = 1.0
let c = (cheb_coef $n $min $max)

print "Approximation:\n\t x \t func(x) \t approx \t |diff| < 1e-12"
for i in 0..20 {
    let x = (mapper ($i | into float) 0.0 20.0 $min $max)
    let f = (test_func $x)
    let approx = (cheb_approx $x $n $min $max $c)
    let check = (if (($approx - $f) | math abs) < 1e-12 { "yes" } else { "no" })
    print $"\t($x | into string --decimals 3) \t($f | into string --decimals 10) \t($approx | into string --decimals 10) \t($check)"
}
