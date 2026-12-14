# Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# Nu has no Unicode character names in its standard library.
let names = {
    "65": "LATIN CAPITAL LETTER A"
    "246": "LATIN SMALL LETTER O WITH DIAERESIS"
    "1046": "CYRILLIC CAPITAL LETTER ZHE"
    "8364": "EURO SIGN"
    "119070": "MUSICAL SYMBOL G CLEF"
}

# UTF-8 encoder: code point to a list of bytes
def utf8-encode [cp: int] {
    if $cp < 0x80 {
        [$cp]
    } else if $cp < 0x800 {
        [(0xC0 + ($cp // 64)) (0x80 + ($cp mod 64))]
    } else if $cp < 0x10000 {
        [(0xE0 + ($cp // 4096)) (0x80 + (($cp // 64) mod 64)) (0x80 + ($cp mod 64))]
    } else {
        [(0xF0 + ($cp // 262144)) (0x80 + (($cp // 4096) mod 64)) (0x80 + (($cp // 64) mod 64)) (0x80 + ($cp mod 64))]
    }
}

# UTF-8 decoder: list of bytes to a code point
def utf8-decode [bytes: list<int>] {
    let b0 = $bytes.0
    if $b0 < 0x80 {
        $b0
    } else if $b0 < 0xE0 {
        (($b0 mod 32) * 64) + ($bytes.1 mod 64)
    } else if $b0 < 0xF0 {
        (($b0 mod 16) * 4096) + (($bytes.1 mod 64) * 64) + ($bytes.2 mod 64)
    } else {
        (($b0 mod 8) * 262144) + (($bytes.1 mod 64) * 4096) + (($bytes.2 mod 64) * 64) + ($bytes.3 mod 64)
    }
}

def hex-digits [v: int, width: int] {
    $v | format number | get upperhex | str replace "0x" "" | fill --alignment right --character "0" --width $width
}

print "Char  Name                                 Unicode  UTF-8         Decoded"
for cp in [0x0041 0x00F6 0x0416 0x20AC 0x1D11E] {
    let bytes = (utf8-encode $cp)
    let decoded = (utf8-decode $bytes)
    let hex = ($bytes | each { |b| hex-digits $b 2 } | str join " ")
    let n = if $cp <= 0xFFFF { 4 } else { 5 }
    let m = if $decoded <= 0xFFFF { 12 } else { 11 }
    let char = (char --integer $cp)
    let back = (char --integer $decoded)
    let name = ($names | get ($cp | into string))
    print $"($char)('' | fill --width ($n - 1))  ($name | fill --width 35)  U+(hex-digits $cp 5)  ($hex | fill --width $m)  ($back)"
}
