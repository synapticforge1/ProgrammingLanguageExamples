# Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data and output format (the computed e and `1 | math exp` as the library's e, each rounded to 14 significant digits, D74). See ATTRIBUTION.md.

# rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14 digits
# before the point, round that, scale back (assumes 1e-9 < x < 1e14, where the scale is an exact power of ten);
# Nu prints a float in the shortest form
def fmt [x: float] {
    mut s = 1.0
    while ($x * $s) < 1e13 { $s = $s * 10.0 }
    while ($x * $s) >= 1e14 { $s = $s / 10.0 }
    let v = $x * $s
    mut n = ($v | math floor)
    let d = $v - $n
    if $d > 0.5 or ($d == 0.5 and ($n mod 2) == 1) { $n = $n + 1 }
    ($n / $s) | into string
}

let e = do {|n| (1 / $n + 1) ** $n } (2. ** 52)
print $"Computed e = (fmt $e)"
print $"Real e = (fmt (1 | math exp))"
