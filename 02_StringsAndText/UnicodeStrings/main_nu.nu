# Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let u = "abcdé"
# split chars gives one string per grapheme; decode the UTF-8 bytes of the last one into its code point
let bytes = ($u | split chars | last | into binary)
let n = ($bytes | bytes length)
let lead = ($bytes | bytes at 0..0 | into int)
let mask = if $n == 1 { 0x7F } else if $n == 2 { 0x1F } else if $n == 3 { 0x0F } else { 0x07 }
mut cp = ($lead | bits and $mask)
for i in 1..<$n {
    $cp = ($cp * 64) + ($bytes | bytes at $i..$i | into int | bits and 0x3F)
}
print $cp
