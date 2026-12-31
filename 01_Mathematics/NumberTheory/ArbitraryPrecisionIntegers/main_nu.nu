# Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu's integers are 64-bit, so the power is a small digit-array integer: little-endian limbs of base 10^8 in a list, and
# 5^(4^(3^2)) = 5^(2^18) is 18 squarings of 5. Interpreted Nu runs about a million list operations a second (a plain
# schoolbook square would take minutes), so a square is Karatsuba down to 64 limbs, and the top three recursion levels run
# their sub-squares with par-each (about 10 s on 32 cores, about 60 s on one).

const BASE = 100000000
const LEAF = 64

# carries and borrows left to right over a list of columns (floor division, so negative columns borrow);
# the last carry is dropped, so the list must be long enough to hold the value
def norm [c: list<int>] {
  let n = ($c | length)
  generate {|st|
    if $st.i >= $n { } else {
      let v = ($c | get $st.i) + $st.carry
      let q = $v // $BASE
      {out: ($v - $q * $BASE), next: {i: ($st.i + 1), carry: $q}}
    }
  } {i: 0, carry: 0}
}

def zeros [k: int] { 0..<$k | each {0} }

# square of a short number, column by column (pairs i < j counted twice, plus the square of the middle limb)
def school [a: list<int>] {
  let m = ($a | length)
  let cols = (0..<(2 * $m - 1) | each {|k|
    let lo = if $k >= $m { $k - $m + 1 } else { 0 }
    let lim = [(($k - 1) // 2) ($m - 1)] | math min
    mut s = 0
    if $lim >= $lo {
      let cnt = $lim - $lo + 1
      let left = ($a | skip $lo | first $cnt)
      let right = ($a | skip ($k - $lim) | first $cnt | reverse)
      $s = 2 * ($left | zip $right | each {|p| $p.0 * $p.1} | math sum)
    }
    if ($k mod 2) == 0 {
      let x = ($a | get ($k // 2))
      $s = $s + $x * $x
    }
    $s
  })
  norm ($cols ++ [0])
}

# Karatsuba square: a is normalised, the result has exactly 2 * len(a) limbs
def ksq [a: list<int>, par: int] {
  let n = ($a | length)
  if $n <= $LEAF { return (school $a) }
  let h = ($n + 1) // 2
  let a0 = ($a | first $h)
  let a1 = ($a | skip $h)
  let a1p = ($a1 ++ (zeros ($h - ($n - $h))))
  let s = (norm (($a0 | zip $a1p | each {|p| $p.0 + $p.1}) ++ [0]))
  let parts = if $par > 0 {
    [$a0 $a1 $s] | par-each --keep-order -t 3 {|x| ksq $x ($par - 1)}
  } else {
    [$a0 $a1 $s] | each {|x| ksq $x 0}
  }
  let z0 = $parts.0
  let z2 = $parts.1
  let zs = $parts.2
  let m = ($zs | length)
  let z0p = ($z0 ++ (zeros ($m - ($z0 | length))))
  let z2p = ($z2 ++ (zeros ($m - ($z2 | length))))
  let mid = ($zs | zip $z0p | zip $z2p | each {|t| $t.0.0 - $t.0.1 - $t.1})
  let base = ($z0 ++ $z2)
  let raw = (($base | first $h) ++ ($base | skip $h | first $m | zip $mid | each {|p| $p.0 + $p.1}) ++ ($base | skip ($h + $m)))
  norm $raw
}

def trim [a: list<int>] {
  mut r = $a
  while ($r | length) > 1 and ($r | last) == 0 { $r = ($r | drop 1) }
  $r
}

def limbs_to_string [a: list<int>] {
  let top = ($a | last | into string)
  let rest = ($a | drop 1 | reverse | each {|x| $x | into string | fill -a right -c '0' -w 8} | str join)
  $top + $rest
}

mut a = [5]
for i in 0..<18 {
  let par = if ($a | length) >= 1000 { 3 } else { 0 }
  $a = (trim (ksq $a $par))
}
let s = (limbs_to_string $a)
let len = ($s | str length)
print $"5**4**3**2 = ($s | str substring 0..<20)...($s | str substring ($len - 20)..) and has ($len) digits"
