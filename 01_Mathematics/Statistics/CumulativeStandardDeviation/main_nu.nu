# Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The state is a record {sum, sum2, n}: the command takes it with one number and returns the new state and the result.

def calculate [state: record, x: float] {
    let sum = $state.sum + $x
    let sum2 = $state.sum2 + $x * $x
    let n = $state.n + 1.0
    {
        state: {sum: $sum, sum2: $sum2, n: $n}
        result: ($sum2 / $n - ($sum * $sum) / ($n * $n) | math sqrt)
    }
}

# 14 significant digits (D74): scale so the value has 14 digits before the point, round that (an exact tie goes to the even
# digit), scale back. Nu prints the shortest form; string interpolation keeps the ".0" of a whole number, like Python's repr.
def fmt [x: float] {
    if $x <= 0.0 { return $"($x)" }
    mut s = 1.0
    while ($x * $s) < 1e13 { $s = $s * 10.0 }
    while ($x * $s) >= 1e14 { $s = $s / 10.0 }
    let v = $x * $s
    mut n = ($v | math floor)
    let d = $v - $n
    if $d > 0.5 or ($d == 0.5 and ($n mod 2) == 1) { $n = $n + 1 }
    $"($n / $s)"
}

mut state = {sum: 0.0, sum2: 0.0, n: 0.0}
for value in [2 4 4 4 5 5 7 9] {
    let r = calculate $state ($value | into float)
    $state = $r.state
    print $"($value), (fmt $r.result)"
}
