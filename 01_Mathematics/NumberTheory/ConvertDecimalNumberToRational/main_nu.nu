# Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
# Transliterated from main_ts.ts (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def to-fraction [x: float] {
    let tolerance = 0.0
    mut h1 = 1.0
    mut h2 = 0.0
    mut k1 = 0.0
    mut k2 = 1.0
    mut b = $x
    mut go = true
    while $go {
        let a = ($b | math floor)
        mut aux = $h1
        $h1 = $a * $h1 + $h2
        $h2 = $aux
        $aux = $k1
        $k1 = $a * $k1 + $k2
        $k2 = $aux
        $b = 1.0 / ($b - $a)
        $go = (($x - $h1 / $k1 | math abs) > $x * $tolerance)
    }
    $"($h1 | math round | into int)/($k1 | math round | into int)"
}

for d in [0.9054054 0.518518 0.75] {
    print $"($d) (to-fraction $d)"
}
for s in ("0.9054054 0.518518 0.75" | split row " ") {
    print $"($s) (to-fraction ($s | into float))"
}
