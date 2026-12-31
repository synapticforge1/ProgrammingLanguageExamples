# Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

const PI = 3.141592653589793

# Numerical integration method
def simpson3_8 [f: closure, a: float, b: float, n: int] {
    let h = ($b - $a) / $n
    let h1 = $h / 3.0
    # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
    let inner = (1..(3 * $n - 1) | reverse | each {|j|
        (if $j mod 3 != 0 { 3.0 } else { 2.0 }) * (do $f ($a + $h1 * $j))
    } | math sum)
    $h * ((do $f $a) + (do $f $b) + $inner) / 8.0
}

const A = 12

def spouge_coefs [] {
    mut k1_factrl = 1.0
    mut c = [(2.0 * $PI | math sqrt)]
    for k in 1..<$A {
        $c = ($c | append (($A - $k | into float | math exp) * ($A - $k) ** ($k - 0.5) / $k1_factrl))
        $k1_factrl = $k1_factrl * (0 - $k)
    }
    $c
}

def gamma_spouge [z: float] {
    let coefs = (spouge_coefs)
    mut accum = ($coefs | first)
    for k in 1..<$A {
        $accum = $accum + ($coefs | get $k) / ($z + $k)
    }
    $accum * (0.0 - ($z + $A) | math exp) * ($z + $A) ** ($z + 0.5) / $z
}

def gamma_incomplete_q [a: float, x: float] {
    let h = 0.015  # approximate integration step size
    let aa1 = $a - 1
    let f0 = {|t| $t ** $aa1 * (0.0 - $t | math exp) }

    # this cuts off the tail of the integration to speed things up
    mut y = $aa1
    while (do $f0 $y) * ($x - $y) > 2.0e-8 and $y < $x { $y = $y + 0.4 }
    if $y > $x { $y = $x }

    1.0 - (simpson3_8 $f0 0.0 $y ($y / $h | math floor)) / (gamma_spouge $a)
}

def chi2_uniform_distance [ds: list<int>] {
    let expected = ($ds | math sum) / ($ds | length)
    ($ds | each {|d| ($d - $expected) ** 2 } | math sum) / $expected
}

def chi2_probability [dof: int, distance: float] {
    gamma_incomplete_q (0.5 * $dof) (0.5 * $distance)
}

def chi_is_uniform [dset: list<int>, significance: float] {
    let dof = ($dset | length) - 1
    let dist = (chi2_uniform_distance $dset)
    (chi2_probability $dof $dist) > $significance
}

let dsets = [
    [199809, 200665, 199607, 200270, 199649]
    [522573, 244456, 139979, 71531, 21461]
]

for ds in $dsets {
    print $"Data set: [($ds | str join ', ')]"
    let dist = (chi2_uniform_distance $ds)
    let dof = ($ds | length) - 1
    print $"dof: ($dof) distance: ($dist | into string --decimals 4)"
    let prob = (chi2_probability $dof $dist)
    print $"probability: ($prob | into string --decimals 4)"
    print $"uniform?  (if (chi_is_uniform $ds 0.05) { 'Yes' } else { 'No' })"
}
