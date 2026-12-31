# Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu's integers are 64-bit, so q, r and t are small digit-array integers: little-endian limbs in base 10^14, all of them
# 0..10^14-1 except the top one, which carries the sign (r is negative at times). k, l and n stay small and are plain ints.

const BASE = 100000000000000

# a followed by zero limbs, n limbs in all
def pad [a: list<int>, n: int] {
  if ($a | length) == $n { $a } else { $a ++ (1..($n - ($a | length)) | each { 0 }) }
}

# a * ma + b * mb + c
def linear [a: list<int>, ma: int, b: list<int>, mb: int, c: int = 0] {
  let n = [($a | length) ($b | length) 1] | math max
  # // and mod round down, so a negative column borrows; the carry after the last column becomes the top limb
  let columns = (pad $a $n) | zip (pad $b $n)
  # Note (Nu 0.118): `append null` adds nothing to a list, so the text "end" marks the end of the columns.
  mut res = $columns | append "end" | generate {|p, carry|
    if $p == "end" { {out: $carry} } else {
      let v = $p.0 * $ma + $p.1 * $mb + $carry
      {out: ($v mod $BASE), next: ($v // $BASE)}
    }
  } $c
  # drop zero limbs at the top, and fold a top limb of -1 into the one below
  while ($res | length) > 1 and ($res | last) in [0 -1] {
    let sign = $res | last
    $res = $res | drop 1
    if $sign == -1 { $res = ($res | drop 1) ++ [(($res | last) - $BASE)] }
  }
  $res
}

def is_negative [a: list<int>] { ($a | last) < 0 }

# the three top limbs as a float
def top [a: list<int>] {
  pad ($a | last 3 | reverse) 3 | reduce --fold 0.0 {|limb, x| $x * $BASE + $limb }
}

# a // b for a small quotient: estimated from the top limbs, then corrected with the exact remainder
def floor_div [a: list<int>, b: list<int>] {
  let ratio = (top $a) / (top $b) * (($BASE | into float) ** (($a | length) - ($b | length)))
  mut quotient = $ratio | math floor | into int
  mut rem = linear $a 1 $b (0 - $quotient)
  while (is_negative $rem) {
    $quotient -= 1
    $rem = linear $rem 1 $b 1
  }
  loop {
    let following = linear $rem 1 $b (-1)
    if (is_negative $following) { break }
    $quotient += 1
    $rem = $following
  }
  $quotient
}

# the next digit and the generator's state after it
def next_digit [state: record] {
  mut s = $state
  loop {
    # 4 * q + r - t < n * t
    if (is_negative (linear (linear $s.q 4 $s.r 1) 1 $s.t (-1 - $s.n))) {
      let result = $s.n
      let nr = linear $s.r 10 $s.t (-10 * $s.n)
      $s.n = (floor_div (linear $s.q 30 $s.r 10) $s.t) - 10 * $s.n
      $s.q = linear $s.q 10 $s.q 0
      $s.r = $nr
      return {digit: $result, state: $s}
    } else {
      let nr = linear $s.q (2 * $s.l) $s.r $s.l
      let numerator = linear $s.q (7 * $s.k) $s.r $s.l 2
      $s.q = linear $s.q $s.k $s.q 0
      $s.t = linear $s.t $s.l $s.t 0
      $s.l += 2
      $s.k += 1
      $s.n = floor_div $numerator $s.t
      $s.r = $nr
    }
  }
}

mut state = {q: [1], r: [0], t: [1], k: 1, n: 3, l: 3}
mut line = ""
for count in 1..1000 {
  let step = next_digit $state
  $state = $step.state
  $line += ($step.digit | into string)
  if $count mod 40 == 0 {
    print $line
    $line = ""
  }
}
