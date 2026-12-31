# Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
# Transliterated from main_java.java (Rosetta Code has no Nu solution; Nu has no sha1 command). Task text: GFDL 1.3. See ATTRIBUTION.md.
def rotl [x: int, n: int] {
    (($x bit-shl $n) bit-or ($x bit-shr (32 - $n))) bit-and 0xffffffff
}

def sha1 [message: string] {
    let raw = ($message | encode utf-8)
    let n = ($raw | bytes length)
    let total = ((($n + 9 + 63) // 64) * 64)
    let bits = $n * 8
    let bytes = (
        (0..<$n | each { |i| $raw | bytes at $i..$i | into int })
        | append 0x80
        | append (0..<($total - $n - 9) | each { 0 })
        # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
        | append (0..7 | reverse | each { |i| ($bits // (256 ** $i)) mod 256 })
    )
    mut st = [0x67452301 0xefcdab89 0x98badcfe 0x10325476 0xc3d2e1f0]
    for blk in 0..<($total // 64) {
        mut w = (0..<16 | each { |j|
            let o = $blk * 64 + $j * 4
            (($bytes | get $o) * 16777216) + (($bytes | get ($o + 1)) * 65536) + (($bytes | get ($o + 2)) * 256) + ($bytes | get ($o + 3))
        })
        for j in 16..<80 {
            let v = ($w | get ($j - 3)) bit-xor ($w | get ($j - 8)) bit-xor ($w | get ($j - 14)) bit-xor ($w | get ($j - 16))
            $w = ($w | append (rotl $v 1))
        }
        mut a = ($st | get 0)
        mut b = ($st | get 1)
        mut c = ($st | get 2)
        mut d = ($st | get 3)
        mut e = ($st | get 4)
        for j in 0..<80 {
            let r = $j // 20
            let nb = $b bit-xor 0xffffffff
            let f = if $r == 0 {
                ($b bit-and $c) bit-or ($nb bit-and $d)
            } else if $r == 2 {
                ($b bit-and $c) bit-or ($b bit-and $d) bit-or ($c bit-and $d)
            } else {
                $b bit-xor $c bit-xor $d
            }
            let k = if $r == 0 { 0x5a827999 } else if $r == 1 { 0x6ed9eba1 } else if $r == 2 { 0x8f1bbcdc } else { 0xca62c1d6 }
            let temp = ((rotl $a 5) + $f + $e + $k + ($w | get $j)) bit-and 0xffffffff
            $e = $d
            $d = $c
            $c = (rotl $b 30)
            $b = $a
            $a = $temp
        }
        $st = [
            ((($st | get 0) + $a) bit-and 0xffffffff)
            ((($st | get 1) + $b) bit-and 0xffffffff)
            ((($st | get 2) + $c) bit-and 0xffffffff)
            ((($st | get 3) + $d) bit-and 0xffffffff)
            ((($st | get 4) + $e) bit-and 0xffffffff)
        ]
    }
    $st | each { |s| $s | format number | get lowerhex | str replace '0x' '' | fill -a right -c '0' -w 8 } | str join
}

print (sha1 "Ars longa, vita brevis")
