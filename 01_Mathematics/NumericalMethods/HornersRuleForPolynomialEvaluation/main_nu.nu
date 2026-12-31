# Rosetta Code: Horner's rule for polynomial evaluation - https://rosettacode.org/wiki/Horner's_rule_for_polynomial_evaluation
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def horner [coeffs: list<int>, x: int] {
    $coeffs | reverse | reduce --fold 0 {|c, acc| $acc * $x + $c }
}

print (horner [-19 7 -4 6] 3)
