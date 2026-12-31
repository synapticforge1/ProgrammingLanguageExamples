# Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no printf with a width and precision: fmt10 writes a value as %10.6f by hand (scale by 1e6, round half up, pad).

# reduced row echelon form of a list of rows (lists of floats)
def rref [m: list] {
  mut m = $m
  let row_count = ($m | length)
  let col_count = ($m | get 0 | length)
  mut lead = 0
  mut r = 0
  while $r < $row_count {
    if $col_count <= $lead { return $m }
    mut i = $r
    while ($m | get $i | get $lead) == 0 {
      $i = $i + 1
      if $row_count == $i {
        $i = $r
        $lead = $lead + 1
        if $col_count == $lead { return $m }
      }
    }
    let ri = ($m | get $i)
    let rr = ($m | get $r)
    $m = ($m | update $i $rr | update $r $ri)
    let div = ($m | get $r | get $lead)
    if $div != 0 {
      let scaled = ($m | get $r | each {|x| $x / $div })
      $m = ($m | update $r $scaled)
    }
    let pivot_row = ($m | get $r)
    for k in 0..<$row_count {
      if $k != $r {
        let mult = ($m | get $k | get $lead)
        let reduced = ($m | get $k | zip $pivot_row | each {|p| $p.0 - $p.1 * $mult })
        $m = ($m | update $k $reduced)
      }
    }
    $lead = $lead + 1
    $r = $r + 1
  }
  $m
}

def inverse [m: list] {
  let n = ($m | length)
  # augment by identity matrix to the right
  let aug = (0..<$n | each {|i|
    ($m | get $i) | append (0..<$n | each {|j| if $i == $j { 1.0 } else { 0.0 } })
  })
  let reduced = (rref $aug)
  $reduced | each {|row| $row | skip $n }
}

# one value as %10.6f
def fmt10 [x: float] {
  let v = (($x | math abs) * 1000000.0 + 0.5 | math floor | into int)
  let ip = ($v // 1000000)
  let fp = ($v mod 1000000 | into string | fill -a right -c '0' -w 6)
  let sign = if $x < 0 { "-" } else { "" }
  ($sign + ($ip | into string) + "." + $fp) | fill -a right -w 10
}

def show [m: list, title: string] {
  print $title
  print ""
  let n = ($m | length)
  for r in 0..<$n {
    let vals = ($m | get $r | each {|v| fmt10 $v } | str join " ")
    let open = if $r == 0 { "[[" } else { " [" }
    let close = if $r == ($n - 1) { "]]" } else { "]" }
    print ($open + $vals + $close)
  }
  print ""
}

let a = [[1.0 2.0 3.0] [4.0 1.0 6.0] [7.0 8.0 9.0]]
show (inverse $a) "Inverse of A is :"

let b = [[2.0 -1.0 0.0] [-1.0 2.0 -1.0] [0.0 -1.0 2.0]]
show (inverse $b) "Inverse of B is :"
