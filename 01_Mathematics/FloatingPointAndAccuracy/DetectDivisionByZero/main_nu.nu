# Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def div-check [x: int, y: int] {
    try {
        $x / $y
    } catch {
        "Attempt to divide by zero"
    }
}

print (div-check 0 40)
print (div-check 40 0)
