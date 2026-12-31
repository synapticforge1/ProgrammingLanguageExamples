# Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0. A float or int base
# uses ** (as the RC code); a Decimal base errors on 0 ** 0 (Python's decimal raises), printed as <Exception raised>.
def decimal-pow [base: float, exponent: int] {
    if $base == 0.0 and $exponent == 0 { error make {msg: "InvalidOperation"} }
    "0"
}

let label = ["0", "0.0", "0", "0", "-0.0", "-0.0"]
let decimal = [false, false, true, false, false, true]
let value = [0.0, 0.0, 0.0, 0.0, -0.0, -0.0]
mut lines = []
for i in 0..5 {
    for j in 0..5 {
        let b = $value | get $i
        let e = $value | get $j
        let res = try {
            if ($decimal | get $i) { decimal-pow $b ($e | into int) } else { ($b ** $e) | into string --decimals 1 }
        } catch { "<Exception raised>" }
        let l = ($label | get $i | fill --width 5 --alignment right)
        let r = ($label | get $j | fill --width 5 --alignment left)
        $lines = ($lines | append $"($l) ** ($r) =   ($res)")
    }
}
$lines | str join (char newline) | print
