# Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def bsearch [a: list<int>, x: int] {
  mut i = 0
  mut j = (($a | length) - 1)
  while $i <= $j {
    let k = ($i + (($j - $i) // 2))
    let v = ($a | get $k)
    if $v == $x { return $k }
    if $v < $x { $i = $k + 1 } else { $j = $k - 1 }
  }
  -1
}

def bsearch-r [a: list<int>, x: int, i: int, j: int] {
  if $j < $i { return (-1) }
  let k = ($i + (($j - $i) // 2))
  let v = ($a | get $k)
  if $v == $x { return $k }
  if $v < $x { bsearch-r $a $x ($k + 1) $j } else { bsearch-r $a $x $i ($k - 1) }
}

def report [x: int, i: int] {
  if $i >= 0 { print $"($x) is at index ($i)." } else { print $"($x) is not found." }
}

let a = [-31 0 1 2 2 4 65 83 99 782]
report 2 (bsearch $a 2)
report 782 (bsearch $a 782)
report 5 (bsearch-r $a 5 0 (($a | length) - 1))
report -31 (bsearch-r $a (-31) 0 (($a | length) - 1))
