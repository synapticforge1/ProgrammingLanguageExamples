# Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu integers are signed 64-bit, so this file holds the minimal big-number arithmetic the task needs: a 168-bit unsigned
# number (3 x 56-bit limbs in a list, least significant first) with add, subtract, compare, multiply and divide by a
# small number (up to 127), and modular multiplication by double-and-add (p is 167 bits, so every sum fits 168 bits).
const BASE = 72057594037927936 # 2 ** 56
const ZERO = [0 0 0]
const ONE = [1 0 0]

# x * m + a
def mul-small-add [x: list<int>, m: int, a: int] {
    mut r = []
    mut carry = $a
    for w in $x {
        let t = $w * $m + $carry
        $r = ($r | append ($t mod $BASE))
        $carry = $t // $BASE
    }
    $r
}

# {q, rem}: x / m and x mod m
def div-small [x: list<int>, m: int] {
    mut q = []
    mut rem = 0
    for w in ($x | reverse) {
        let t = $rem * $BASE + $w
        $q = ($q | prepend ($t // $m))
        $rem = $t mod $m
    }
    {q: $q, rem: $rem}
}

# x / m, without the remainder
def quot [x: list<int>, m: int] { (div-small $x $m).q }

def at-least [a: list<int>, b: list<int>] {
    let a2 = $a.2
    let b2 = $b.2
    if $a2 != $b2 { return ($a2 > $b2) }
    let a1 = $a.1
    let b1 = $b.1
    if $a1 != $b1 { return ($a1 > $b1) }
    $a.0 >= $b.0
}

def add-big [a: list<int>, b: list<int>] {
    let t0 = $a.0 + $b.0
    let t1 = $a.1 + $b.1 + ($t0 // $BASE)
    let t2 = $a.2 + $b.2 + ($t1 // $BASE)
    [($t0 mod $BASE) ($t1 mod $BASE) $t2]
}

# a - b, a >= b
def sub-big [a: list<int>, b: list<int>] {
    mut t0 = $a.0 - $b.0
    mut t1 = $a.1 - $b.1
    mut t2 = $a.2 - $b.2
    if $t0 < 0 { $t0 = $t0 + $BASE; $t1 = $t1 - 1 }
    if $t1 < 0 { $t1 = $t1 + $BASE; $t2 = $t2 - 1 }
    [$t0 $t1 $t2]
}

# a, b < n
def add-mod [a: list<int>, b: list<int>, n: list<int>] {
    let s = (add-big $a $b)
    if (at-least $s $n) { sub-big $s $n } else { $s }
}

# the bits of x, most significant first, without leading zeros
def bits-of [x: list<int>] {
    mut bits = []
    for w in $x {
        mut v = $w
        for _ in 1..56 {
            $bits = ($bits | append ($v mod 2))
            $v = $v // 2
        }
    }
    $bits | reverse | skip while {|bit| $bit == 0 }
}

def mul-mod [a: list<int>, b: list<int>, n: list<int>] {
    mut r = $ZERO
    for bit in (bits-of $b) {
        $r = (add-mod $r $r $n)
        if $bit == 1 { $r = (add-mod $r $a $n) }
    }
    $r
}

def mod-pow [a: list<int>, b: list<int>, n: list<int>] {
    mut x = $ONE
    mut y = $a
    mut e = $b
    while $e != $ZERO {
        let dm = (div-small $e 2)
        if $dm.rem == 1 { $x = (mul-mod $x $y $n) }
        $y = (mul-mod $y $y $n)
        $e = $dm.q
    }
    $x
}

def parse-dec [s: string] {
    mut r = $ZERO
    for c in ($s | split chars) { $r = (mul-small-add $r 10 ($c | into int)) }
    $r
}

def to-dec [v: list<int>] {
    mut x = $v
    mut digits = ""
    loop {
        let dm = (div-small $x 10)
        $digits = ($dm.rem | into string) + $digits
        $x = $dm.q
        if $x == $ZERO { break }
    }
    $digits
}

# {root1, root2, exists}
def ts [n: list<int>, p: list<int>] {
    let pm1 = (sub-big $p $ONE)
    let half = (quot $pm1 2) # (p - 1) / 2

    if (mod-pow $n $half $p) != $ONE { return {root1: $ZERO, root2: $ZERO, exists: false} }

    mut q = $pm1
    mut ss = 0
    while $q.0 mod 2 == 0 {
        $ss = $ss + 1
        $q = (quot $q 2)
    }

    if $ss == 1 {
        let r1 = (mod-pow $n (quot (add-big $p $ONE) 4) $p) # (p + 1) / 4
        return {root1: $r1, root2: (sub-big $p $r1), exists: true}
    }

    mut z = [2 0 0]
    while (mod-pow $z $half $p) != $pm1 { $z = (add-big $z $ONE) }

    mut c = (mod-pow $z $q $p)
    mut r = (mod-pow $n (quot (add-big $q $ONE) 2) $p) # (q + 1) / 2
    mut t = (mod-pow $n $q $p)
    mut m = $ss

    while $t != $ONE {
        mut i = 0
        mut zz = $t
        while $zz != $ONE and $i < ($m - 1) {
            $zz = (mul-mod $zz $zz $p)
            $i = $i + 1
        }
        mut b = $c
        mut k = $m - $i - 1
        while $k > 0 {
            $b = (mul-mod $b $b $p)
            $k = $k - 1
        }
        $r = (mul-mod $r $b $p)
        $c = (mul-mod $b $b $p)
        $t = (mul-mod $t $c $p)
        $m = $i
    }
    {root1: $r, root2: (sub-big $p $r), exists: true}
}

def test [ns: string, ps: string] {
    let sol = (ts (parse-dec $ns) (parse-dec $ps))
    print $"n = ($ns) p = ($ps)"
    if $sol.exists {
        print $"\t  roots : (to-dec $sol.root1) (to-dec $sol.root2)"
    } else {
        print "\t  no solution exists"
    }
}

test "10" "13"
test "56" "101"
test "1030" "10009"
test "44402" "100049"
test "665820697" "1000000009"
test "881398088036" "1000000000039"
test "41660815127637347468140745042827704103445750172002" "100000000000000000000000000000000000000000000000577"
