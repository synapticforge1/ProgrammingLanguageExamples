# Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The 10 printed decimals are the stable ones: reciprocal differences magnify rounding, so later ones depend on the math library (D74).

def thiele_interpolator [x: list<float>, y: list<float>] {
    let n = ($y | length)
    mut rho = ($y | each {|yi| [$yi] })
    for i in 0..($n - 2) {
        let r1 = (($x | get $i) - ($x | get ($i + 1))) / (($rho | get $i | get 0) - ($rho | get ($i + 1) | get 0))
        $rho = ($rho | update $i ($rho | get $i | append $r1))
    }
    for i in 2..<$n {
        for j in 0..<($n - $i) {
            let row = ($rho | get $j)
            let next = ($rho | get ($j + 1))
            let r = (($x | get $j) - ($x | get ($j + $i))) / (($row | get ($i - 1)) - ($next | get ($i - 1))) + ($next | get ($i - 2))
            $rho = ($rho | update $j ($row | append $r))
        }
    }
    let rho0 = ($rho | get 0)

    {|xin: float|
        mut a = 0.0
        # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
        for i in (2..<$n | reverse) {
            $a = ($xin - ($x | get ($i - 1))) / (($rho0 | get $i) - ($rho0 | get ($i - 2)) + $a)
        }
        ($y | get 0) + ($xin - ($x | get 0)) / (($rho0 | get 1) + $a)
    }
}

# task 1: build 32 row trig table
let x_val = (0..<32 | each {|i| $i * 0.05 })
let t_sin = ($x_val | each {|x| $x | math sin })
let t_cos = ($x_val | each {|x| $x | math cos })
let t_tan = ($x_val | each {|x| $x | math tan })

# task 2: define inverses
let i_sin = (thiele_interpolator $t_sin $x_val)
let i_cos = (thiele_interpolator $t_cos $x_val)
let i_tan = (thiele_interpolator $t_tan $x_val)

# task 3: demonstrate identities
print (6 * (do $i_sin 0.5) | into string --decimals 10)
print (3 * (do $i_cos 0.5) | into string --decimals 10)
print (4 * (do $i_tan 1.0) | into string --decimals 10)
