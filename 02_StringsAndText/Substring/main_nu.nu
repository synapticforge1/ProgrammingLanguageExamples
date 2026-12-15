# Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let s = "abcdefgh"
let n = 2
let m = 3
let start = $n - 1
# starting from n=2 characters in and m=3 in length;
print ($s | str substring $start..($start + $m - 1))
# starting from n characters in, up to the end of the string;
print ($s | str substring $start..)
# whole string minus last character;
print ($s | str substring 0..(($s | str length) - 2))
# starting from a known character 'd' within the string and of m length;
let indx = ($s | str index-of "d")
print ($s | str substring $indx..($indx + $m - 1))
# starting from a known substring "cd" within the string and of m length.
let indx2 = ($s | str index-of "cd")
print ($s | str substring $indx2..($indx2 + $m - 1))
