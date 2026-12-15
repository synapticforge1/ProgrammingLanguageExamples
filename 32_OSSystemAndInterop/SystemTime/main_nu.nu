# Rosetta Code: System time - https://rosettacode.org/wiki/System_time
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
let now = (date now)
print -e $now
print $"System time read: year >= 2025: (($now | format date '%Y' | into int) >= 2025)"
