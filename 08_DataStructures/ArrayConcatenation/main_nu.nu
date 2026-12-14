# Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
let a = [1 2 3 4 5]
let b = [6 6 6 6 6]
let c = $a ++ $b
# also: [...$a ...$b], $a | append $b, $b | prepend $a, [$a $b] | flatten
print $"($a) ~ ($b) => ($c)"
