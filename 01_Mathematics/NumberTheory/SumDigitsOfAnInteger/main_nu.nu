# Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Changed for Nu 0.117: generate takes its start value as an argument, not as pipeline input.
def digits [r: int] {
  let start = $in
  generate {|n| if $n < $r { {out: $n} } else {out: ($n mod $r) next: ($n // $r)} } $start
}

# math abs: the sign is dropped as main_py.py does
[[1 10] [12345 10] [-123045 10] [0xfe 16] [0xf0e 16]] | each {|p| $p.0 | math abs | digits $p.1 | math sum } | each {|s| print $s } | ignore
