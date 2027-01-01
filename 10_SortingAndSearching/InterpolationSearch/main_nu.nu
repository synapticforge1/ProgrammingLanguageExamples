# Original example from this collection (not a Rosetta Code task): Interpolation search
# Transliterated from main_py.py.

def interpolation-search [a: list<int>, val: int] {
  mut low = 0
  mut high = ($a | length) - 1
  while $low <= $high and $val >= ($a | get $low) and $val <= ($a | get $high) {
    let bottom = $a | get $low
    let top = $a | get $high
    if $bottom == $top { return $low } # val lies between two equal numbers, so it is that number
    # `into int` truncates a float towards zero
    let index = $low + ((($high - $low | into float) / ($top - $bottom) * ($val - $bottom)) | into int)
    let found = $a | get $index
    if $found == $val { return $index }
    if $found < $val { $low = $index + 1 } else { $high = $index - 1 }
  }
  -1
}

def show [a: list<int>, val: int] {
  let index = interpolation-search $a $val
  if $index >= 0 { print $"($val): index ($index)" } else { print $"($val): not in the list" }
}

def print-list [a: list<int>] {
  print $"[($a | str join ', ')]"
}

let numbers = [1 2 3 4 5 6 7 8]
print-list $numbers
for val in [6 1 8 0 9] { show $numbers $val }

let primes = [2 3 5 7 11 13 17 19 23 29 31]
print-list $primes
for val in [2 3 13 29 31 1 12 40] { show $primes $val }

let single = [4]
print-list $single
show $single 4
