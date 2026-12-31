# Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
# Adapted from the Rosetta Code Nu solution (GFDL 1.3), updated for Nu 0.117 (`each { into record } | values` now fails on a row of integers, so each column is read with `get`) and the shared test data and output format of main_py.py. See ATTRIBUTION.md.
def 'matrix transpose' [] {
  let m = $in
  0..<($m | first | length) | each {|c| $m | each {|r| $r | get $c } }
}

def print-matrix [label: string, m: list] {
  print $"($label):"
  for r in $m { print $"  ($r | to nuon)" }
  print ""
}

let m = [[1 2 3] [4 5 6] [7 8 9]]
print-matrix "Original" $m
print-matrix "Transposed" ($m | matrix transpose)
