# Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# the list without its zero coefficients at the end (normalized)
def trim [poly: list] {
    mut p = $poly
    while ($p | length) > 0 and ($p | last) == 0 { $p = ($p | drop 1) }
    $p
}

def degree [poly: list] { ($poly | length) - 1 }

def poly_div [n: list, d: list] {
    let divisor = (trim $d)
    mut rest = (trim $n)
    let dd = (degree $divisor)
    mut dn = (degree $rest)
    if $dd < 0 { error make {msg: "division by zero"} }
    if $dn < $dd { return {q: [0], r: $rest} }
    mut q = (0..<$dn | each { 0 })
    while $dn >= $dd {
        let shift = $dn - $dd
        let shifted = (0..<($dn + 1) | each {|i| if $i < $shift { 0 } else { $divisor | get ($i - $shift) } })
        let mult = ($rest | last) / ($shifted | last | into float)
        $q = ($q | update $shift $mult)
        $rest = (trim ($rest | zip $shifted | each {|p| $p.0 - $p.1 * $mult }))
        $dn = (degree $rest)
    }
    {q: $q, r: $rest}
}

# the coefficients as a list, like Python's repr
# Note (Nu 0.118): "into string" drops the ".0" of a whole float (-27.0 gives -27), but string interpolation keeps it.
def show [poly: list] {
    let items = ($poly | each {|x| $"($x)" })
    $"[($items | str join ', ')]"
}

print "POLYNOMIAL LONG DIVISION"
let n = [-42 0 -12 1]
let d = [-3 1 0 0]
print $"  (show $n) / (show $d) ="
let result = (poly_div $n $d)
print $" (show $result.q) remainder (show $result.r)"
