# Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
# Transliterated from main_rs.rs (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The coefficients print with 4 decimals (D74): the last digits of the full values differ by algorithm, CPU and library.

def transpose-matrix [matrix: list] {
  0..<($matrix | get 0 | length) | each {|j| $matrix | each {|row| $row | get $j } }
}

def matrix-multiply [a: list, b: list] {
  let columns = (transpose-matrix $b)
  $a | each {|row|
    $columns | each {|column| $row | zip $column | reduce --fold 0.0 {|p, acc| $acc + $p.0 * $p.1 } }
  }
}

def inverse [matrix: list] {
  let n = ($matrix | length)
  mut augmented = ($matrix | enumerate | each {|r|
    $r.item | append (0..<$n | each {|j| if $r.index == $j { 1.0 } else { 0.0 } })
  })

  # Gaussian elimination
  for i in 0..<$n {
    mut max_el = ($augmented | get $i | get $i | math abs)
    mut max_row = $i
    mut k = $i + 1
    while $k < $n {
      let el = ($augmented | get $k | get $i | math abs)
      if $el > $max_el {
        $max_el = $el
        $max_row = $k
      }
      $k = $k + 1
    }

    let pivot_row = ($augmented | get $max_row)
    $augmented = ($augmented | update $max_row ($augmented | get $i) | update $i $pivot_row)

    $k = $i + 1
    while $k < $n {
      let factor = ($augmented | get $k | get $i) / ($pivot_row | get $i)
      let reduced = ($augmented | get $k | zip $pivot_row | each {|p| $p.0 - $factor * $p.1 })
      $augmented = ($augmented | update $k $reduced)
      $k = $k + 1
    }
  }

  # Back substitution
  # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
  for i in (0..<$n | reverse) {
    let pivot_row = ($augmented | get $i)
    let divisor = ($pivot_row | get $i)
    mut j = $i - 1
    while $j >= 0 {
      let factor = ($augmented | get $j | get $i) / $divisor
      let reduced = ($augmented | get $j | zip $pivot_row | each {|p| $p.0 - $factor * $p.1 })
      $augmented = ($augmented | update $j $reduced)
      $j = $j - 1
    }
    $augmented = ($augmented | update $i ($pivot_row | each {|v| $v / $divisor }))
  }

  $augmented | each {|row| $row | skip $n }
}

# Nu has no printf: one value with 4 decimals (scale by 10000, round half up)
def fixed4 [x: float] {
  let v = (($x | math abs) * 10000.0 + 0.5 | math floor | into int)
  let sign = if $x < 0 { "-" } else { "" }
  $sign + ($v // 10000 | into string) + "." + ($v mod 10000 | into string | fill -a right -c '0' -w 4)
}

let height = [1.47 1.50 1.52 1.55 1.57 1.60 1.63 1.65 1.68 1.70 1.73 1.75 1.78 1.80 1.83]
let weight = [52.21 53.12 54.48 55.84 57.20 58.57 59.93 61.29 63.11 64.47 66.28 68.10 69.92 72.19 74.46]

# X matrix: [1.0, h, h^2]
let x = ($height | each {|h| [1.0 $h ($h * $h)] })
# y matrix: [w]
let y = ($weight | each {|w| [$w] })

let xt = (transpose-matrix $x)
let xtx = (matrix-multiply $xt $x)
let xtx_inv = (inverse $xtx)
let xtx_inv_xt = (matrix-multiply $xtx_inv $xt)
let result = (matrix-multiply $xtx_inv_xt $y)

print ("[" + ($result | flatten | each {|b| fixed4 $b } | str join " ") + "]")
