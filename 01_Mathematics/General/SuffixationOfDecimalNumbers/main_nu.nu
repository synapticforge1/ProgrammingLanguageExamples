# Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# fixed: value with `digits` decimals, written by scaling by 10^digits, rounding and inserting the point.
def fixed [value: float, digits: int] {
    let scaled = ($value * (10.0 ** $digits) | math round | into int)
    mut s = ($scaled | into string)
    if $digits == 0 { return $s }
    while ($s | str length) <= $digits { $s = $"0($s)" }
    let cut = ($s | str length) - $digits
    $"($s | str substring ..<$cut).($s | str substring $cut..)"
}

# digits < 0: not given
def suffize [input: string, digits: int, base: int] {
    let suffixes = ["", "K", "M", "G", "T", "P", "E", "Z", "Y", "X", "W", "V", "U", "googol"]
    let exponent_distance = if $base == 2 { 10 } else { 3 }
    mut num = ($input | str trim | str replace --all "," "")
    mut sign = ""
    if ($num | str starts-with "+") or ($num | str starts-with "-") {
        $sign = ($num | str substring 0..<1)
        $num = ($num | str substring 1..)
    }
    mut value = ($num | into float | math abs)

    mut suffix_index = 0
    if $base == 10 and $value >= 1e100 {
        $suffix_index = 13
        $value = $value / 1e100
    } else if $value > 1.0 {
        let magnitude = (($value | math ln) / (($base | into float) | math ln) | math floor)
        $suffix_index = ([(($magnitude / $exponent_distance) | math floor | into int), 12] | math min)
        $value = $value / ((($base | into float) ** ($exponent_distance * $suffix_index)))
    }

    mut num_str = ""
    if $digits >= 0 {
        $num_str = (fixed $value $digits)
    } else {
        $num_str = (fixed $value 3 | str trim --right --char "0" | str trim --right --char ".")
    }
    let tail = if $base == 2 { "i" } else { "" }
    $"($sign)($num_str)($suffixes | get $suffix_index)($tail)"
}

# digits -1: not given; base 0: not given
let tests = [
    ["87,654,321", -1, 0],
    ["-998,877,665,544,332,211,000", 3, 0],
    ["+112,233", 0, 0],
    ["16,777,216", 1, 0],
    ["456,789,100,000,000", 2, 0],
    ["456,789,100,000,000", 2, 10],
    ["456,789,100,000,000", 5, 2],
    ["456,789,100,000.000e+00", 0, 10],
    ["+16777216", -1, 2],
    ["1.2e101", -1, 0],
]
for t in $tests {
    let num = $t.0
    let digits = $t.1
    let base = $t.2
    mut label = $num
    if $digits >= 0 or $base != 0 {
        $label = if $digits >= 0 { $"($label) ($digits)" } else { $"($label) None" }
    }
    if $base != 0 { $label = $"($label) ($base)" }
    let b = if $base == 0 { 10 } else { $base }
    print $"($label) : (suffize $num $digits $b)"
}
