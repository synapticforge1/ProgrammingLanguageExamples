# Rosetta Code: Cut a rectangle - https://rosettacode.org/wiki/Cut_a_rectangle
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu values are immutable, so walk marks a copy of the grid for its children instead of marking and unmarking
# one shared grid as the C code does; it returns the number of paths found (C's cnt increments).
def walk [grid: list<int>, y: int, x: int, h: int, w: int, last: int, next: list<int>] {
  if $y == 0 or $y == $h or $x == 0 or $x == $w {
    return 2
  }
  let t = $y * ($w + 1) + $x
  let g = ($grid | update $t 1 | update ($last - $t) 1)
  mut n = 0
  if ($g | get ($t + ($next | get 0))) == 0 { $n += (walk $g $y ($x - 1) $h $w $last $next) }
  if ($g | get ($t + ($next | get 1))) == 0 { $n += (walk $g ($y - 1) $x $h $w $last $next) }
  if ($g | get ($t + ($next | get 2))) == 0 { $n += (walk $g $y ($x + 1) $h $w $last $next) }
  if ($g | get ($t + ($next | get 3))) == 0 { $n += (walk $g ($y + 1) $x $h $w $last $next) }
  $n
}

# One pass of C's solve over an h x w rectangle (h even, w > 2, h > 2): the paths from the centre column
# plus one. C's recursive second call for an even width is a second such pass in the transposed shape.
def solve-part [h: int, w: int] {
  let cy = ($h // 2)
  let cx = ($w // 2)
  let last = ($h + 1) * ($w + 1) - 1
  let next = [(-1) (-$w - 1) 1 ($w + 1)]
  mut cnt = 0
  mut g = (0..$last | each { 0 })
  mut x = $cx + 1
  while $x < $w {
    let t = $cy * ($w + 1) + $x
    $g = ($g | update $t 1 | update ($last - $t) 1)
    $cnt += (walk $g ($cy - 1) $x $h $w $last $next)
    $x += 1
  }
  $cnt + 1
}

def solve [hh: int, ww: int] {
  mut h = $hh
  mut w = $ww
  if ($h mod 2) != 0 { let t = $w; $w = $h; $h = $t }
  if ($h mod 2) != 0 { return 0 }
  if $w == 1 { return 1 }
  if $w == 2 { return $h }
  if $h == 2 { return $w }
  let first = (solve-part $h $w)
  if $h == $w { return ($first * 2) }
  if ($w mod 2) == 0 {
    # C: solve(w, h, 0): w is even and w > 2, so h2 = w is the height and w2 = h the width; h > 2 too
    return ($first + (solve-part $w $h))
  }
  $first
}

for y in 1..9 {
  for x in 1..$y {
    if ($x mod 2) == 0 or ($y mod 2) == 0 {
      print $"($y) x ($x): (solve $y $x)"
    }
  }
}
