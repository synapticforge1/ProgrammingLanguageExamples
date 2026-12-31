# Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def matrix-mul [m1: list, m2: list] {
  let cols = ($m2 | first | length)
  $m1 | each {|row|
    0..<$cols | each {|c|
      0..<($row | length) | each {|k| ($row | get $k) * ($m2 | get $k | get $c) } | math sum
    }
  }
}

def identity [size: int] {
  0..<$size | each {|i| 0..<$size | each {|j| if $i == $j { 1 } else { 0 } } }
}

def matrix-exp [m: list, pow: int] {
  if $pow < 0 { error make { msg: "Only non-negative, integer powers allowed" } }
  mut accumulator = (identity ($m | length))
  for _ in 0..<$pow {
    $accumulator = (matrix-mul $accumulator $m)
  }
  $accumulator
}

def print-table [data: list] {
  for row in $data {
    print ($row | each {|cell| $cell | into string | fill --alignment right --width 5 } | str join " ")
  }
}

let m = [[3 2] [2 1]]
for i in 0..10 {
  print $"\n($i):"
  print-table (matrix-exp $m $i)
}
