# Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
# Transliterated from main_java.java (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu lists are immutable values: every sort takes a list and returns the sorted list.
def swap-at [a: list<int>, i: int, j: int] {
  let x = ($a | get $i)
  let y = ($a | get $j)
  $a | update $i $y | update $j $x
}

def bubble-sort [list: list<int>] {
  mut a = $list
  mut n = ($a | length)
  while $n != 0 {
    mut n2 = 0
    for i in 1..<$n {
      if ($a | get ($i - 1)) > ($a | get $i) {
        $a = (swap-at $a $i ($i - 1))
        $n2 = $i
      }
    }
    $n = $n2
  }
  $a
}

def insertion-sort [list: list<int>] {
  mut a = $list
  for index in 1..<($a | length) {
    let value = ($a | get $index)
    mut sub = ($index - 1)
    while $sub >= 0 and ($a | get $sub) > $value {
      $a = ($a | update ($sub + 1) ($a | get $sub))
      $sub = ($sub - 1)
    }
    $a = ($a | update ($sub + 1) $value)
  }
  $a
}

def quick-rec [list: list<int>, first: int, last: int] {
  if $last - $first < 1 { return $list }
  mut a = $list
  let pivot = ($a | get ($first + (($last - $first) // 2)))
  mut left = $first
  mut right = $last
  while $left <= $right {
    while ($a | get $left) < $pivot { $left = ($left + 1) }
    while ($a | get $right) > $pivot { $right = ($right - 1) }
    if $left <= $right {
      $a = (swap-at $a $left $right)
      $left = ($left + 1)
      $right = ($right - 1)
    }
  }
  if $first < $right { $a = (quick-rec $a $first $right) }
  if $left < $last { $a = (quick-rec $a $left $last) }
  $a
}

def quick-sort [list: list<int>] {
  quick-rec $list 0 (($list | length) - 1)
}

def radix-sort [list: list<int>] {
  mut a = $list
  let max = ($a | math max)
  mut exponent = 1
  while ($max // $exponent) > 0 {
    let e = $exponent
    mut count = (0..<10 | each { 0 })
    for v in $a {
      let d = (($v // $e) mod 10)
      $count = ($count | update $d (($count | get $d) + 1))
    }
    for i in 1..9 {
      $count = ($count | update $i (($count | get $i) + ($count | get ($i - 1))))
    }
    mut output = ($a | each { 0 })
    # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
    for i in (0..(($a | length) - 1) | reverse) {
      let t = ((($a | get $i) // $e) mod 10)
      let pos = (($count | get $t) - 1)
      $output = ($output | update $pos ($a | get $i))
      $count = ($count | update $t (($count | get $t) - 1))
    }
    $a = $output
    $exponent = ($exponent * 10)
  }
  $a
}

def shell-sort [list: list<int>] {
  mut a = $list
  let n = ($a | length)
  for gap in [701 301 132 57 23 10 4 1] {
    if $gap < $n {
      for i in $gap..<$n {
        let temp = ($a | get $i)
        mut j = $i
        while $j >= $gap and ($a | get ($j - $gap)) > $temp {
          $a = ($a | update $j ($a | get ($j - $gap)))
          $j = ($j - $gap)
        }
        $a = ($a | update $j $temp)
      }
    }
  }
  $a
}

# Fixed-seed LCG so every language produces the same sequence
def random-seq [n: int] {
  mut state = 12345
  mut r = []
  for _ in 0..<$n {
    $state = (($state * 1103515245 + 12345) bit-and 0x7fffffff)
    $r = ($r | append (1 + (($state bit-shr 8) mod (10 * $n))))
  }
  $r
}

def make-seq [kind: int, n: int] {
  match $kind {
    0 => (0..<$n | each { 1 })
    1 => (0..<$n | each { |i| $i + 1 })
    _ => (random-seq $n)
  }
}

def run-sort [j: int, a: list<int>] {
  match $j {
    0 => (bubble-sort $a)
    1 => (insertion-sort $a)
    2 => (quick-sort $a)
    3 => (radix-sort $a)
    _ => (shell-sort $a)
  }
}

let sort_titles = ["Bubble" "Insert" "Quick" "Radix" "Shell"]
let seq_titles = ["All Ones" "Ascending" "Random"]
for n in [1 10 100 300] {
  for i in 0..<3 {
    for j in 0..<5 {
      let seq = (make-seq $i $n)
      let t0 = (date now)
      let a = (run-sort $j $seq)
      let micros = (((date now) - $t0) / 1us | math round)
      let ok = (($a | length) < 2) or (($a | window 2 | all { |p| ($p | get 0) <= ($p | get 1) }))
      let sum = ($a | math sum)
      print $"($seq_titles | get $i) ($sort_titles | get $j) n=($n) sorted=($ok) sum=($sum)"
      print -e $"time ($seq_titles | get $i) ($sort_titles | get $j) n=($n): ($micros) us"
    }
  }
}
