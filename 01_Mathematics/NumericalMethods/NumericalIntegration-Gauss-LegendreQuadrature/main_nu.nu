# Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

const PI = 3.141592653589793

# the coefficients of the Legendre polynomials 0 to N, one list per degree, lowest power first
def lege-coef [N: int] {
    mut lcoef = [[1.0] [0.0 1.0]]
    for n in 2..$N {
        let p1 = ($lcoef | get ($n - 1))
        let p2 = ($lcoef | get ($n - 2)) ++ [0.0 0.0]
        let row = (0..$n | each {|i|
            let up = (if $i == 0 { 0.0 } else { $p1 | get ($i - 1) })
            ((2 * $n - 1) * $up - ($n - 1) * ($p2 | get $i)) / $n
        })
        $lcoef = ($lcoef | append [$row])
    }
    $lcoef
}

# Horner's rule, from the highest power down
def lege-eval [coef: list<float>, x: float] {
    $coef | reverse | reduce --fold 0.0 {|c, s| $s * $x + $c }
}

def lege-diff [lcoef: list, n: int, x: float] {
    $n * ($x * (lege-eval ($lcoef | get $n) $x) - (lege-eval ($lcoef | get ($n - 1)) $x)) / ($x * $x - 1)
}

# one {root, weight} record per node
def lege-roots [N: int] {
    let lcoef = (lege-coef $N)
    1..$N | each {|i|
        mut x = ($PI * ($i - 0.25) / ($N + 0.5) | math cos)
        # Note (64-bit floats): waiting for x == x1 can loop forever between neighbouring doubles, so a step of 1e-14 ends the loop.
        loop {
            let x1 = $x
            $x = $x - (lege-eval ($lcoef | get $N) $x) / (lege-diff $lcoef $N $x)
            if (($x - $x1) | math abs) <= 1e-14 { break }
        }
        let d = (lege-diff $lcoef $N $x)
        {root: $x, weight: (2 / ((1 - $x * $x) * $d * $d))}
    }
}

def lege-inte [f: closure, a: float, b: float, N: int] {
    let c1 = ($b - $a) / 2
    let c2 = ($b + $a) / 2
    $c1 * (lege-roots $N | each {|r| $r.weight * (do $f ($c1 * $r.root + $c2)) } | math sum)
}

for n in 3..9 {
    let v = (lege-inte {|x| $x | math exp } (-3.0) 3.0 $n)
    # 8 decimals are 10 significant digits here; a float prints without trailing zeros
    print $"($n)   ($v | math round --precision 8 | into string)"
}
