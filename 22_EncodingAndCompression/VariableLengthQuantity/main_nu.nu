# Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# Octets of the quantity, most significant group first, continuation flag on all but the last.
def to-seq [x: int] {
    mut i = 9
    while $i > 0 {
        if (($x bit-and (127 bit-shl ($i * 7))) != 0) { break }
        $i = $i - 1
    }
    mut out = []
    for j in 0..$i {
        let b = (($x bit-shr (($i - $j) * 7)) bit-and 127)
        $out = ($out | append (if $j == $i { $b } else { $b bit-or 128 }))
    }
    $out
}

def from-seq [seq: list<int>] {
    mut r = 0
    for b in $seq {
        $r = (($r bit-shl 7) bit-or ($b bit-and 127))
        if ($b bit-and 128) == 0 { break }
    }
    $r
}

# Printing for the shared output: octets as groups of eight bits joined by '_'.
def octet-bits [b: int] {
    # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
    (0..7 | reverse | each {|k| if (($b bit-shr $k) bit-and 1) == 1 { '1' } else { '0' } }) | str join
}

def bin-string [x: int] {
    mut n = 1
    while $n < 8 and (($x bit-shr (8 * $n)) != 0) { $n = $n + 1 }
    (0..($n - 1) | reverse | each {|i| octet-bits (($x bit-shr (8 * $i)) bit-and 255) }) | str join '_'
}

# Most significant group first, continuation flag set on all but the first octet.
def vlq-string [seq: list<int>] {
    ($seq | enumerate | each {|e| octet-bits (($e.item bit-and 127) bit-or (if $e.index > 0 { 128 } else { 0 })) }) | str join '_'
}

for x in [254 255 256 257 65534 65535 65536 65537 0x200000 0x1fffff] {
    let s = (to-seq $x)
    print $"int: ($x | into string | fill -a right -w 7) bin: (bin-string $x | fill -a right -w 26) vlq: (vlq-string $s | fill -a right -w 35) vlq->int: (from-seq $s | into string | fill -a right -w 7)"
}
