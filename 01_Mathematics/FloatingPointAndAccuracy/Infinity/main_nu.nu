# Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
# Transliterated from main_kt.kt (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def show [x: float] {
    print ($x | into string | $in in ["inf", "-inf"])
    print ($x | into string | $in not-in ["inf", "-inf", "NaN"])
    print $"($x < 0) ($x > 0)"
}

show inf
show (-1 * inf)
