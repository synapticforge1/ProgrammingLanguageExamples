# Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
# Transliterated from main_go.go (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no struct layout or bit fields (its integers are 64-bit), so the program emulates the layout:
# one bit per pin in a word, then the two bytes of that word as a binary value, whose length is reported.
let names = [CD RD TD DTR SG DSR RTS CTS RI]
let word = (1 bit-shl 8) bit-or (1 bit-shl 2) bit-or (1 bit-shl 0)  # RI, TD, CD
let raw = [($word mod 256) ($word // 256)] | each {|x| $x | into binary --compact } | bytes collect
print "RS-232 9-pin plug emulated in Nu as a 2-byte binary value, one bit per pin"
print $"size: ($raw | bytes length) bytes"
print $"word: 0x($raw | bytes reverse | encode hex --lower)"
print ($names | enumerate | each {|p| $"($p.item)=(($word bit-shr $p.index) bit-and 1)" } | str join " ")
