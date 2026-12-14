# Original example from this collection (not a Rosetta Code task): SHA1Vault
# Transliterated from main_py.py. Nu's hash command has no SHA-1, so it is written by hand (one block per message).
def rol [x: int, n: int] {
    (($x | bits shl $n) | bits or ($x | bits shr (32 - $n))) | bits and 0xFFFFFFFF
}

def bytes-of [s: string] {
    $s | encode utf-8 | encode hex | split chars | chunks 2 | each { |p| $p | str join | into int --radix 16 }
}

def hex-of [bytes: list<int>] {
    let digits = ("0123456789abcdef" | split chars)
    $bytes | each { |b| ($digits | get ($b // 16)) + ($digits | get ($b mod 16)) } | str join
}

# SHA-1 of a message shorter than 56 bytes (a single 64-byte block); returns the 20 digest bytes.
def sha1 [msg: list<int>] {
    let len = ($msg | length)
    let pad = (0..<(64 - $len) | each { |i| if $i == 0 { 128 } else { 0 } })
    let padded = ($msg | append $pad)
    let bits = $len * 8
    let block = ($padded | enumerate | each { |e| if $e.index == 63 { $bits | bits and 255 } else if $e.index == 62 { ($bits | bits shr 8) | bits and 255 } else { $e.item } })
    mut w = (0..<16 | each { |i|
        let j = $i * 4
        (($block | get $j | bits shl 24) | bits or ($block | get ($j + 1) | bits shl 16) | bits or ($block | get ($j + 2) | bits shl 8) | bits or ($block | get ($j + 3)))
    })
    for i in 16..<80 {
        let x = (($w | get ($i - 3)) | bits xor ($w | get ($i - 8)) | bits xor ($w | get ($i - 14)) | bits xor ($w | get ($i - 16)))
        $w = ($w | append (rol $x 1))
    }
    mut a = 0x67452301
    mut b = 0xEFCDAB89
    mut c = 0x98BADCFE
    mut d = 0x10325476
    mut e = 0xC3D2E1F0
    for i in 0..<80 {
        mut f = 0
        mut k = 0
        if $i < 20 {
            $f = (($b | bits and $c) | bits or (($b | bits xor 0xFFFFFFFF) | bits and $d))
            $k = 0x5A827999
        } else if $i < 40 {
            $f = ($b | bits xor $c | bits xor $d)
            $k = 0x6ED9EBA1
        } else if $i < 60 {
            $f = (($b | bits and $c) | bits or ($b | bits and $d) | bits or ($c | bits and $d))
            $k = 0x8F1BBCDC
        } else {
            $f = ($b | bits xor $c | bits xor $d)
            $k = 0xCA62C1D6
        }
        let t = ((rol $a 5) + $f + $e + $k + ($w | get $i)) | bits and 0xFFFFFFFF
        $e = $d
        $d = $c
        $c = (rol $b 30)
        $b = $a
        $a = $t
    }
    let h = [
        ((0x67452301 + $a) | bits and 0xFFFFFFFF)
        ((0xEFCDAB89 + $b) | bits and 0xFFFFFFFF)
        ((0x98BADCFE + $c) | bits and 0xFFFFFFFF)
        ((0x10325476 + $d) | bits and 0xFFFFFFFF)
        ((0xC3D2E1F0 + $e) | bits and 0xFFFFFFFF)
    ]
    0..<20 | each { |i| (($h | get ($i // 4)) | bits shr (24 - 8 * ($i mod 4))) | bits and 255 }
}

# XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
def sha1-xor [data: list<int>, key: string] {
    let mask = (sha1 (bytes-of $key))
    $data | enumerate | each { |e| $e.item | bits xor ($mask | get ($e.index mod 20)) }
}

def main [] {
    let text = "Default Secret Message"
    let key = "standard-key"
    let enc = (sha1-xor (bytes-of $text) $key)
    let dec = (sha1-xor $enc $key)
    print $"Message:   ($text)"
    print $"Encrypted: (hex-of $enc)"
    print $"Decrypted: ((hex-of $dec) | decode hex | decode utf-8)"
}
