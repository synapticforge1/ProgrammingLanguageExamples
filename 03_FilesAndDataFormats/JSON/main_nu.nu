# Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let sample = { blue: [1 2], ocean: "water" }
print ($sample | to json --raw)

let data = '{ "foo": 1, "bar": [10, "apples"] }' | from json
print $"foo = ($data.foo)"
print $"bar = ($data.bar | to json --raw)"
