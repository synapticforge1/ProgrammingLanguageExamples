# Original example from this collection (not a Rosetta Code task): Fibonacci search
# Transliterated from main_py.py.
def fibonacci-search [lys: list<int>, val: int] {
  let n = ($lys | length)
  mut fib_m_minus_2 = 0
  mut fib_m_minus_1 = 1
  mut fib_m = $fib_m_minus_1 + $fib_m_minus_2
  while $fib_m < $n {
    $fib_m_minus_2 = $fib_m_minus_1
    $fib_m_minus_1 = $fib_m
    $fib_m = $fib_m_minus_1 + $fib_m_minus_2
  }
  mut index = -1
  while $fib_m > 1 {
    let i = ([($index + $fib_m_minus_2) ($n - 1)] | math min)
    let item = ($lys | get $i)
    if $item < $val {
      $fib_m = $fib_m_minus_1
      $fib_m_minus_1 = $fib_m_minus_2
      $fib_m_minus_2 = $fib_m - $fib_m_minus_1
      $index = $i
    } else if $item > $val {
      $fib_m = $fib_m_minus_2
      $fib_m_minus_1 = $fib_m_minus_1 - $fib_m_minus_2
      $fib_m_minus_2 = $fib_m - $fib_m_minus_1
    } else {
      return $i
    }
  }
  if $fib_m_minus_1 != 0 and $index < $n - 1 and ($lys | get ($index + 1)) == $val {
    return ($index + 1)
  }
  -1
}

def show [lys: list<int>, val: int] {
  let index = (fibonacci-search $lys $val)
  if $index >= 0 { print $"($val): index ($index)" } else { print $"($val): not in the list" }
}

def print-list [lys: list<int>] {
  print $"[($lys | str join ', ')]"
}

let numbers = [1 2 3 4 5 6 7 8 9 10 11]
print-list $numbers
for val in [6 1 11 0 12] { show $numbers $val }

let primes = [2 3 5 7 11 13 17 19 23 29 31]
print-list $primes
for val in [2 3 13 29 31 1 12 40] { show $primes $val }
