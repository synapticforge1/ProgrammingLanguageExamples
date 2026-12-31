# Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).
# Nu has no big integers: a number is a list of decimal digits, least significant first. The bank runs once to year 255
# and reports years 25 and 200 to 255 on the way (each year's balance is the same as a separate run to that year).

const E = "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351"

def big-of [v0: int]: nothing -> list<int> {
    mut v = $v0
    mut d = []
    while $v > 0 {
        $d = ($d | append ($v mod 10))
        $v = ($v // 10)
    }
    $d
}

def big-trim [d: list<int>]: nothing -> list<int> {
    mut r = $d
    while ($r | length) > 0 {
        if ($r | last) == 0 {
            $r = ($r | drop 1)
        } else {
            break
        }
    }
    $r
}

def big-mul-small [a: list<int>, k: int]: nothing -> list<int> {
    mut d = $a
    mut carry = 0
    for i in 0..<($d | length) {
        let v = ($d | get $i) * $k + $carry
        $d = ($d | update $i ($v mod 10))
        $carry = ($v // 10)
    }
    while $carry > 0 {
        $d = ($d | append ($carry mod 10))
        $carry = ($carry // 10)
    }
    $d
}

def big-cmp [a: list<int>, b: list<int>]: nothing -> int {
    let la = ($a | length)
    let lb = ($b | length)
    if $la != $lb {
        return (if $la < $lb { -1 } else { 1 })
    }
    mut i = $la - 1
    while $i >= 0 {
        let x = ($a | get $i)
        let y = ($b | get $i)
        if $x != $y {
            return (if $x < $y { -1 } else { 1 })
        }
        $i = $i - 1
    }
    0
}

def big-add [a: list<int>, b: list<int>]: nothing -> list<int> {
    let la = ($a | length)
    let lb = ($b | length)
    let n = (if $la > $lb { $la } else { $lb })
    mut out = []
    mut carry = 0
    for i in 0..<$n {
        let x = (if $i < $la { $a | get $i } else { 0 })
        let y = (if $i < $lb { $b | get $i } else { 0 })
        let v = $x + $y + $carry
        $out = ($out | append ($v mod 10))
        $carry = ($v // 10)
    }
    if $carry > 0 {
        $out = ($out | append $carry)
    }
    $out
}

# a - b, requires a >= b
def big-sub [a: list<int>, b: list<int>]: nothing -> list<int> {
    let lb = ($b | length)
    mut d = $a
    mut borrow = 0
    for i in 0..<($d | length) {
        let y = (if $i < $lb { $b | get $i } else { 0 })
        let v = ($d | get $i) - $y - $borrow
        $borrow = (if $v < 0 { 1 } else { 0 })
        $d = ($d | update $i (if $v < 0 { $v + 10 } else { $v }))
    }
    big-trim $d
}

# num / den with 16 decimals, half up (num, den > 0)
def div16 [num: list<int>, den: list<int>]: nothing -> string {
    mut r = $num
    mut q0 = 0
    while (big-cmp $r $den) >= 0 {
        $r = (big-sub $r $den)
        $q0 = $q0 + 1
    }
    mut f = []
    for _ in 0..<17 {
        $r = (big-mul-small $r 10)
        mut dg = 0
        while (big-cmp $r $den) >= 0 {
            $r = (big-sub $r $den)
            $dg = $dg + 1
        }
        $f = ($f | append $dg)
    }
    if ($f | get 16) >= 5 {
        mut i = 15
        loop {
            if $i < 0 { break }
            if ($f | get $i) != 9 { break }
            $f = ($f | update $i 0)
            $i = $i - 1
        }
        if $i >= 0 {
            $f = ($f | update $i (($f | get $i) + 1))
        } else {
            $q0 = $q0 + 1
        }
    }
    $"($q0)." + ($f | first 16 | each {|x| $x | into string } | str join)
}

def pathological-series [] {
    # v(n) = M(n) / M(n-1) with M(k+1) = 111 M(k) - 1130 M(k-1) + 3000 M(k-2): the same sequence, in exact integers
    # (M(k) = -N(k) for k >= 2, where N(0) = 1, N(1) = 2, N(2) = -8; M(2), M(3), M(4) = 8, 148, 1388)
    mut m = (0..100 | each {|_| [] })
    $m = ($m | update 2 (big-of 8) | update 3 (big-of 148) | update 4 (big-of 1388))
    for k in 4..<100 {
        let t = (big-mul-small ($m | get ($k - 2)) 3000)
        let u = (big-add (big-mul-small ($m | get $k) 111) $t)
        let v = (big-sub $u (big-mul-small ($m | get ($k - 1)) 1130))
        $m = ($m | update ($k + 1) $v)
    }
    for n in [3 4 5 6 7 8 20 30 50 100] {
        print $"($n | into string | fill --alignment right --width 4) -> (div16 ($m | get $n) ($m | get ($n - 1)))"
    }
    print ""
}

# value = m / 10^s, rounded to 500 significant digits, half to even
def round500 [m: list<int>, s: int]: nothing -> record {
    let len = ($m | length)
    if $len <= 500 {
        return {m: $m, s: $s}
    }
    let k = $len - 500
    let top = ($m | get ($k - 1))
    mut c = 0
    if $top != 5 {
        $c = (if $top > 5 { 1 } else { -1 })
    } else {
        for i in 0..<($k - 1) {
            if ($m | get $i) != 0 {
                $c = 1
            }
        }
    }
    mut r = ($m | skip $k)
    mut ns = $s - $k
    let odd = ((($r | first) mod 2) == 1)
    if $c > 0 or ($c == 0 and $odd) {
        $r = (big-add $r [1])
        if ($r | length) > 500 {
            $r = ($r | skip 1)
            $ns = $ns - 1
        }
    }
    {m: $r, s: $ns}
}

# 16 decimals, half up: digits above s - 16, plus one when digit s - 17 is 5 or more
def fixed16 [m: list<int>, s: int, neg: bool]: nothing -> string {
    let round_up = ((($s - 17) < ($m | length)) and (($m | get ($s - 17)) >= 5))
    mut r = ($m | skip ($s - 16))
    if $round_up {
        $r = (big-add $r [1])
    }
    let rr = $r
    let len = ($rr | length)
    let total = (if $len > 17 { $len } else { 17 })
    let digits = (0..<$total | each {|i| if $i < $len { $rr | get $i } else { 0 } } | reverse | each {|x| $x | into string })
    let sign = (if $neg and $len > 0 { "-" } else { "" })
    $sign + ($digits | first ($total - 16) | str join) + "." + ($digits | skip ($total - 16) | str join)
}

# the balances after 25 years and after 200, 205, ... 255 years, as 16-decimal text
def bank-run []: nothing -> list<string> {
    let digits = ($E | str replace "." "" | split chars | each {|c| $c | into int } | reverse)
    mut s = ($digits | length) - 1
    mut neg = false
    let p0 = ((0..<$s | each {|_| 0 }) | append 1)
    let r0 = (round500 (big-sub (big-trim $digits) $p0) $s)
    mut m = $r0.m
    $s = $r0.s
    mut out = []
    for year in 1..255 {
        let r1 = (round500 (big-mul-small $m $year) $s)
        $m = $r1.m
        $s = $r1.s
        let p = ((0..<$s | each {|_| 0 }) | append 1)
        if not $neg {
            if (big-cmp $m $p) >= 0 {
                $m = (big-sub $m $p)
            } else {
                $m = (big-sub $p $m)
                $neg = true
            }
        } else {
            $m = (big-add $m $p)
        }
        let r2 = (round500 $m $s)
        $m = $r2.m
        $s = $r2.s
        if $year == 25 or ($year >= 200 and ($year mod 5) == 0) {
            $out = ($out | append (fixed16 $m $s $neg))
        }
    }
    $out
}

def chaotic-bank-society [] {
    let res = (bank-run)
    print $"Bank balance after 25 years =  ($res | get 0)"
    print ""
    for i in 0..11 {
        print $"(200 + 5 * $i) -> ($res | get ($i + 1))"
    }
    print ""
}

def siegfried-rump [] {
    # 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4: 333.75 b^6 = 1335 (b/4) b^5, 5.5 b^8 = 11 (b/2) b^7
    # pos = 333.75 b^6 + 11 a^4 b^2 + 5.5 b^8, neg = a^2 (b^6 + 121 b^4 + 2); pos - neg = -2 here
    let a = 77617
    let b = 33096
    mut pos = (big-of (1335 * ($b // 4)))
    for _ in 0..<5 { $pos = (big-mul-small $pos $b) }
    mut t = (big-of (11 * ($b // 2)))
    for _ in 0..<7 { $t = (big-mul-small $t $b) }
    $pos = (big-add $pos $t)
    $t = (big-of 11)
    for _ in 0..<4 { $t = (big-mul-small $t $a) }
    for _ in 0..<2 { $t = (big-mul-small $t $b) }
    $pos = (big-add $pos $t)
    mut neg = (big-of 1)  # b^6
    for _ in 0..<6 { $neg = (big-mul-small $neg $b) }
    $t = (big-of 121)
    for _ in 0..<4 { $t = (big-mul-small $t $b) }
    $neg = (big-add $neg $t)
    $neg = (big-add $neg (big-of 2))
    $neg = (big-mul-small $neg $a)
    $neg = (big-mul-small $neg $a)
    # r = neg - pos, so the integer clauses sum to -r and f = -r + a / (2b) = (a - r 2b) / (2b)
    $neg = (big-sub $neg $pos)
    $neg = (big-mul-small $neg (2 * $b))
    let av = (big-of $a)
    let den = (big-of (2 * $b))
    if (big-cmp $neg $av) >= 0 {
        print $"rump\(77617, 33096) =  -(div16 (big-sub $neg $av) $den)"
    } else {
        print $"rump\(77617, 33096) =  (div16 (big-sub $av $neg) $den)"
    }
}

pathological-series
chaotic-bank-society
siegfried-rump
