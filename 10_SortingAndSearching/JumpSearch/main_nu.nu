# Original example from this collection (not a Rosetta Code task): Jump search
# Transliterated from main_py.py.

def jump-search [a: list<int>, val: int] {
  let length = $a | length
  let jump = $length | math sqrt | into int # `into int` truncates a float
  mut left = 0
  mut right = 0
  while $left < $length and ($a | get $left) <= $val {
    $right = [($length - 1) ($left + $jump)] | math min
    if ($a | get $left) <= $val and ($a | get $right) >= $val { break }
    $left = $left + $jump
  }
  if $left >= $length or ($a | get $left) > $val { return (-1) }
  $right = [($length - 1) $right] | math min
  mut i = $left
  while $i <= $right and ($a | get $i) <= $val {
    if ($a | get $i) == $val { return $i }
    $i = $i + 1
  }
  -1
}

def show [a: list<int>, val: int] {
  let index = jump-search $a $val
  if $index >= 0 { print $"($val): index ($index)" } else { print $"($val): not in the list" }
}

def print-list [a: list<int>] {
  print $"[($a | str join ', ')]"
}

let numbers = [1 2 3 4 5 6 7 8 9]
print-list $numbers
for val in [5 1 9 0 10] { show $numbers $val }

let primes = [2 3 5 7 11 13 17 19 23 29 31]
print-list $primes
for val in [2 3 13 29 31 1 12 40] { show $primes $val }
