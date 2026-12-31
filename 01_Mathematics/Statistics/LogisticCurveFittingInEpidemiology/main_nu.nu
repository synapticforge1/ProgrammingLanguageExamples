# Rosetta Code: Logistic curve fitting in epidemiology - https://rosettacode.org/wiki/Logistic_curve_fitting_in_epidemiology
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const K = 7.8e9
const n0 = 27
const actual = [
    27, 27, 27, 44, 44, 59, 59, 59, 59, 59, 59, 59, 59, 60, 60,
    61, 61, 66, 83, 219, 239, 392, 534, 631, 897, 1350, 2023, 2820,
    4587, 6067, 7823, 9826, 11946, 14554, 17372, 20615, 24522, 28273,
    31491, 34933, 37552, 40540, 43105, 45177, 60328, 64543, 67103,
    69265, 71332, 73327, 75191, 75723, 76719, 77804, 78812, 79339,
    80132, 80995, 82101, 83365, 85203, 87024, 89068, 90664, 93077,
    95316, 98172, 102133, 105824, 109695, 114232, 118610, 125497,
    133852, 143227, 151367, 167418, 180096, 194836, 213150, 242364,
    271106, 305117, 338133, 377918, 416845, 468049, 527767, 591704,
    656866, 715353, 777796, 851308, 928436, 1000249, 1082054, 1174652
]

def f [r: float] {
    $actual | enumerate | each {|day|
        let eri = ($r * $day.index | math exp)
        let guess = ($n0 * $eri) / (1 + $n0 * ($eri - 1) / $K)
        ($guess - $day.item) ** 2
    } | math sum
}

def solve [func: closure, start: float, epsilon: float] {
    mut guess = $start
    mut delta = if $guess != 0 { $guess } else { 1.0 }
    mut f0 = do $func $guess
    mut factor = 2.0
    while $delta > $epsilon and $guess != ($guess - $delta) {
        let lower = do $func ($guess - $delta)
        if $lower < $f0 {
            $f0 = $lower
            $guess = $guess - $delta
        } else {
            let upper = do $func ($guess + $delta)
            if $upper < $f0 {
                $f0 = $upper
                $guess = $guess + $delta
            } else {
                $factor = 0.5
            }
        }
        $delta = $delta * $factor
    }
    $guess
}

# the variance of the residuals, f r / (length - 1), divided by the sum of the squared slopes d guess / d r
def covariance [r: float] {
    let slopes = $actual | enumerate | each {|day|
        let eri = ($r * $day.index | math exp)
        let denom = 1 + $n0 * ($eri - 1) / $K
        let slope = $n0 * $day.index * $eri * (1 - $n0 / $K) / ($denom * $denom)
        $slope * $slope
    } | math sum
    (f $r) / (($actual | length) - 1) / $slopes
}

# "%.3e" of 0 < x < 1
# Note (Nu 0.118): there is no exponent format, so x is scaled to one digit before the point and the steps are counted.
def exponential [x: float] {
    mut m = $x
    mut e = 0
    while $m < 1 { $m = $m * 10; $e = $e + 1 }
    let digits = $m | into string --decimals 3
    $"($digits)e-($e | fill --alignment right --character '0' --width 2)"
}

let r = solve {|r| f $r } 0.5 0.0
let R0 = (12 * $r | math exp)
print $"The r for the world Covid-19 data is: [($r | into string --decimals 8)] , with covariance of [[(exponential (covariance $r))]]"
print $"The calculated R0 is then [($R0 | into string --decimals 7)]"
