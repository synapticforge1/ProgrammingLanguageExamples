# Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
# Transliterated from main_swift.swift (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu's integers are 64-bit, so the numbers are a small 256-bit unsigned integer: a list of eight 32-bit limbs, little-endian
# (7^73 needs 205 bits).

const W = 4294967296

def big-from [v: int] { [$v, 0, 0, 0, 0, 0, 0, 0] }

def big-cmp [a: list<int>, b: list<int>] {
  mut r = 0
  # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
  for i in (0..7 | reverse) {
    if $r == 0 {
      let x = ($a | get $i)
      let y = ($b | get $i)
      if $x < $y { $r = -1 } else if $x > $y { $r = 1 }
    }
  }
  $r
}

def big-add [a: list<int>, b: list<int>] {
  mut out = []
  mut carry = 0
  for i in 0..7 {
    let s = ($a | get $i) + ($b | get $i) + $carry
    $out = ($out | append ($s mod $W))
    $carry = ($s // $W)
  }
  $out
}

# a - b, for a >= b
def big-sub [a: list<int>, b: list<int>] {
  mut out = []
  mut borrow = 0
  for i in 0..7 {
    mut d = ($a | get $i) - ($b | get $i) - $borrow
    if $d < 0 { $d = $d + $W; $borrow = 1 } else { $borrow = 0 }
    $out = ($out | append $d)
  }
  $out
}

def big-shl2 [a: list<int>] {
  mut out = []
  mut carry = 0
  for i in 0..7 {
    let v = ($a | get $i)
    $out = ($out | append ((($v * 4) mod $W) + $carry))
    $carry = ($v // 1073741824)
  }
  $out
}

# shift right by k bits (k = 1 or 2)
def big-shr [a: list<int>, k: int] {
  let div = (2 ** $k)
  let up = (2 ** (32 - $k))
  mut out = []
  for i in 0..7 {
    let hi = if $i < 7 { $a | get ($i + 1) } else { 0 }
    $out = ($out | append ((($a | get $i) // $div) + (($hi mod $div) * $up)))
  }
  $out
}

def big-times [a: list<int>, m: int] {
  mut out = []
  mut carry = 0
  for i in 0..7 {
    let p = ($a | get $i) * $m + $carry
    $out = ($out | append ($p mod $W))
    $carry = ($p // $W)
  }
  $out
}

def isqrt [num: list<int>] {
  mut x = $num
  let one = (big-from 1)
  mut q = $one
  while (big-cmp $q $x) <= 0 {
    $q = (big-shl2 $q)
  }
  mut r = (big-from 0)
  while (big-cmp $q $one) > 0 {
    $q = (big-shr $q 2)
    let s = (big-add $r $q)            # t = x - r - q
    let ok = ((big-cmp $x $s) >= 0)    # t >= 0
    $r = (big-shr $r 1)
    if $ok {
      $x = (big-sub $x $s)
      $r = (big-add $r $q)
    }
  }
  $r
}

# decimal text, divided by 10 from the top limb down
def to-decimal [num: list<int>] {
  mut n = $num
  mut digits = ""
  mut go = true
  while $go {
    mut rem = 0
    mut out = []
    for i in (0..7 | reverse) {
      let cur = $rem * $W + ($n | get $i)
      $out = ($out | prepend ($cur // 10))
      $rem = ($cur mod 10)
    }
    $digits = $"($rem)($digits)"
    $n = $out
    $go = ($n | any {|v| $v != 0})
  }
  $digits
}

def commatize [num: list<int>, width: int] {
  let s = (to-decimal $num)
  let count = ($s | str length)
  mut out = ""
  for i in 0..<$count {
    if $i > 0 and (($count - $i) mod 3) == 0 { $out = $"($out)," }
    $out = $"($out)($s | str substring $i..$i)"
  }
  $out | fill --alignment right --width $width
}

print "The integer square root of integers from 0 to 65 are:"
print ((0..65 | each {|n| (isqrt (big-from $n) | get 0 | into string) + " " } | str join ""))

print "\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:"
print "power                                    7 ^ power                                                 integer square root"
print "----- --------------------------------------------------------------------------------- -----------------------------------------"
mut p = (big-from 7)
for n in (1..3..73) {
  let a = (commatize $p 84)
  let b = (commatize (isqrt $p) 41)
  print $"(($n | into string | fill --alignment right --width 2)) ($a)   ($b)"
  $p = (big-times $p 49)
}
