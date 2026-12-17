# Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def addsub [x: int, y: int] {
    [($x + $y), ($x - $y)]
}

let r = (addsub 33 12)
print $"33 + 12 = ($r.0)"
print $"33 - 12 = ($r.1)"
