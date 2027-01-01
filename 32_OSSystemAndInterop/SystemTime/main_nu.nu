# Rosetta Code: System time - https://rosettacode.org/wiki/System_time
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
# Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
let now = (date now | date to-timezone UTC)
print -e ($now | format date '%Y-%m-%d %H:%M:%S UTC')
print $"System time read: year >= 2025: (($now | format date '%Y' | into int) >= 2025)"
