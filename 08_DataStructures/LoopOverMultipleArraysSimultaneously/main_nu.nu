# Rosetta Code: Loop over multiple arrays simultaneously - https://rosettacode.org/wiki/Loop_over_multiple_arrays_simultaneously
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let a1 = [a b c]
let a2 = [A B C]
let a3 = [1 2 3]
for i in 0..<($a1 | length) {
    print $"($a1 | get $i)($a2 | get $i)($a3 | get $i)"
}
