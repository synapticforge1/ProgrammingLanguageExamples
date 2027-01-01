# Original example from this collection (not a Rosetta Code task): Exponential search
# Transliterated from main_py.py.
def binary-search [lys: list<int>, val: int] {
  mut first = 0
  mut last = ($lys | length) - 1
  mut index = -1
  while $first <= $last and $index == -1 {
    let mid = ($first + $last) // 2
    let item = ($lys | get $mid)
    if $item == $val {
      $index = $mid
    } else if $val < $item {
      $last = $mid - 1
    } else {
      $first = $mid + 1
    }
  }
  $index
}

def exponential-search [lys: list<int>, val: int] {
  if ($lys | get 0) == $val { return 0 }
  let n = ($lys | length)
  mut index = 1
  while $index < $n and ($lys | get $index) <= $val {
    $index = $index * 2
  }
  binary-search ($lys | first ([$index $n] | math min)) $val
}

def show [lys: list<int>, val: int] {
  let index = (exponential-search $lys $val)
  if $index >= 0 { print $"($val): index ($index)" } else { print $"($val): not in the list" }
}

def print-list [lys: list<int>] {
  print $"[($lys | str join ', ')]"
}

let numbers = [1 2 3 4 5 6 7 8]
print-list $numbers
for val in [3 1 8 0 9] { show $numbers $val }

let primes = [2 3 5 7 11 13 17 19 23 29 31]
print-list $primes
for val in [2 3 13 29 31 1 12 40] { show $primes $val }
