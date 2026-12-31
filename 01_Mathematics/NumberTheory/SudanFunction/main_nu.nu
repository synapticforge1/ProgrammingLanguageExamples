# Rosetta Code: Sudan function - https://rosettacode.org/wiki/Sudan_function
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def F [n: int, x: int, y: int] {
    if $n == 0 {
        $x + $y
    } else if $y == 0 {
        $x
    } else {
        let inner = (F $n $x ($y - 1))
        F ($n - 1) $inner ($inner + $y)
    }
}

print $"F\(1,3,3\) =  (F 1 3 3)"
