# Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def tf [b: bool] {
    if $b { "True" } else { "False" }
}

let s1 = "abracadabra"
let s2 = "abra"
print $"($s1) begins with ($s2): (tf ($s1 | str starts-with $s2))"
print $"($s1) ends with ($s2): (tf ($s1 | str ends-with $s2))"
if ($s1 | str contains $s2) {
    let indices = (0..<($s1 | str length) | where {|i| $s1 | str substring $i.. | str starts-with $s2 } | str join ", ")
    print $"($s1) contains ($s2) at these indices: ($indices)"
} else {
    print $"($s1) does not contain ($s2)."
}
