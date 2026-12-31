# Rosetta Code: Zeckendorf arithmetic - https://rosettacode.org/wiki/Zeckendorf_arithmetic
# Transliterated from main_go.go (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu passes values, not references: each operation takes a {val, len} record and returns the changed one.

const DIG = ["00" "01" "10"]
const DIG1 = ["" "1" "10"]

def new-zeck [x: string] {
    mut val = 0
    mut q = 1
    for ch in ($x | split chars | reverse) {
        $val += ($ch | into int) * $q
        $q *= 2
    }
    {val: $val, len: ((($x | str length) - 1) // 2)}
}

# The bits of $v from position $pos upward, cut to $mask
def bits-at [v: int, pos: int, mask: int] {
    ($v bit-shr $pos) bit-and $mask
}

# $v with the bits of $mask at position $pos set to 0
def clear-bits [v: int, pos: int, mask: int] {
    $v - ((bits-at $v $pos $mask) bit-shl $pos)
}

def zeck-a [z: record, n: int] {
    mut z = $z
    mut i = $n
    loop {
        if $z.len < $i { $z.len = $i }
        let j = bits-at $z.val ($i * 2) 3
        if $j < 2 { break }
        if $j == 2 {
            if (bits-at $z.val (($i + 1) * 2) 1) == 1 {
                $z.val += 1 bit-shl ($i * 2 + 1)
            }
            break
        }
        $z.val = clear-bits $z.val ($i * 2) 3
        $z = zeck-b $z (($i + 1) * 2)
        $i += 1
    }
    $z
}

def zeck-b [z: record, pos: int] {
    if $pos == 0 { return (zeck-inc $z) }
    mut z = $z
    if (bits-at $z.val $pos 1) == 0 {
        $z.val += 1 bit-shl $pos
        $z = zeck-a $z ($pos // 2)
        if $pos > 1 { $z = zeck-a $z ($pos // 2 - 1) }
    } else {
        $z.val = clear-bits $z.val $pos 1
        $z = zeck-b $z ($pos + 1)
        $z = zeck-b $z ($pos - (if $pos > 1 { 2 } else { 1 }))
    }
    $z
}

def zeck-c [z: record, pos: int] {
    if (bits-at $z.val $pos 1) == 1 {
        return {val: (clear-bits $z.val $pos 1), len: $z.len}
    }
    let r = zeck-c $z ($pos + 1)
    if $pos > 0 { zeck-b $r ($pos - 1) } else { zeck-inc $r }
}

def zeck-inc [z: record] {
    zeck-a {val: ($z.val + 1), len: $z.len} 0
}

def zeck-add [z1: record, z2: record] {
    mut z = $z1
    for gn in 0..<(($z2.len + 1) * 2) {
        if (bits-at $z2.val $gn 1) == 1 { $z = zeck-b $z $gn }
    }
    $z
}

def zeck-sub [z1: record, z2: record] {
    mut z = $z1
    for gn in 0..<(($z2.len + 1) * 2) {
        if (bits-at $z2.val $gn 1) == 1 { $z = zeck-c $z $gn }
    }
    while $z.len > 0 and (bits-at $z.val ($z.len * 2) 3) == 0 { $z.len -= 1 }
    $z
}

def zeck-mul [z1: record, z2: record] {
    mut na = $z2
    mut nb = $z2
    mut nr = new-zeck "0"
    for i in 0..(($z1.len + 1) * 2) {
        if (bits-at $z1.val $i 1) == 1 { $nr = zeck-add $nr $nb }
        let nt = $nb
        $nb = zeck-add $nb $na
        $na = $nt
    }
    $nr
}

def zeck-str [z: record] {
    if $z.val == 0 { return "0" }
    mut s = $DIG1 | get (bits-at $z.val ($z.len * 2) 3)
    mut i = $z.len - 1
    while $i >= 0 {
        $s += $DIG | get (bits-at $z.val ($i * 2) 3)
        $i -= 1
    }
    $s
}

print "Addition:"
mut g = new-zeck "10"
for x in ["10" "10" "1001" "1000" "10101"] {
    $g = zeck-add $g (new-zeck $x)
    print (zeck-str $g)
}

print "\nSubtraction:"
print (zeck-str (zeck-sub (new-zeck "1000") (new-zeck "101")))
print (zeck-str (zeck-sub (new-zeck "10101010") (new-zeck "1010101")))

print "\nMultiplication:"
print (zeck-str (zeck-mul (new-zeck "1001") (new-zeck "101")))
print (zeck-str (zeck-add (new-zeck "101010") (new-zeck "101")))
