# Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let s = "\u{8}a\u{0}b\n\rc\u{c}d\u{c3}"
let ctl = ($s | split chars --code-points | where {|c| let n = ($c | into binary | bytes at 0..<1 | into int); $n > 31 and $n != 127 })
print ($ctl | str join)
let kept = ($s | split chars --code-points | where {|c| let n = ($c | into binary | bytes at 0..<1 | into int); $n > 31 and $n < 127 })
print ($kept | str join)
