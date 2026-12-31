# Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu integers are 64 bits wide, so every value is masked to 32 bits.
def bits [x: int] {
    # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
    0..31 | reverse | each {|i| (($x bit-shr $i) bit-and 1) | into string } | str join
}

for n in [0 1 -1 42 -42 2147483647 -2147483648] {
    let b = ($n bit-and 0xFFFFFFFF)
    let flipped = ($b bit-xor 0xFFFFFFFF)
    let plus_one = (($flipped + 1) bit-and 0xFFFFFFFF)
    let result = (if $plus_one >= 0x80000000 { $plus_one - 0x100000000 } else { $plus_one })
    print $"n=($n) bits=(bits $b) flipped=(bits $flipped) plus_one=(bits $plus_one) result=($result)"
}
