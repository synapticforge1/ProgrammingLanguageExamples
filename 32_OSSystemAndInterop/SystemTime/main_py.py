# Rosetta Code: System time - https://rosettacode.org/wiki/System_time
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D43): the time goes to stderr (verify ignores stderr); stdout gets one check line computed from the year read.
# Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
import sys
import time
utc = time.gmtime()
print(time.strftime("%Y-%m-%d %H:%M:%S UTC", utc), file=sys.stderr)
print("System time read: year >= 2025:", str(utc.tm_year >= 2025).lower())
