# Original example from this collection (not a Rosetta Code task): AccuracyTests/rounded
# Transliterated from main_ts.ts, with the language's own maths, rounding and default printing. ../RESULTS.md compares the languages.
# math round sends a half away from zero: 2.5 gives 3, -2.5 gives -3.
def sciround [value: float, sigfigs: int] {
    if $value == 0 { return 0.0 }
    let sign = if $value < 0 { -1 } else { 1 }
    let abs_value = $value | math abs
    let exponent = ($abs_value | math log 10) + 1 | math floor | into int
    # into int cuts off the decimals
    let sigfigp1 = (($abs_value * 10.0 ** ($sigfigs - $exponent + 1) | into int)
        - ($abs_value * 10.0 ** ($sigfigs - $exponent) | into int) * 10)
    let sigfig = (($abs_value * 10.0 ** ($sigfigs - $exponent) | into int)
        - ($abs_value * 10.0 ** ($sigfigs - $exponent - 1) | into int) * 10)
    let wholenumber = if $sigfigp1 == 5 and $sigfig mod 2 == 0 {
        $abs_value * 10.0 ** ($sigfigs - $exponent) | math floor
    } else {
        $abs_value * 10.0 ** ($sigfigs - $exponent) | math round
    }
    $sign * $wholenumber / 10.0 ** ($sigfigs - $exponent)
}

let digt = 10
let numerators = [
    1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18
    56998 56999 57000 57001 57002 57003 57004 57005 57006
]
for num in $numerators {
    print (sciround ($num / 9.0) $digt)
    if $num <= 18 { print (sciround ($num / 7.0) $digt) }
}
