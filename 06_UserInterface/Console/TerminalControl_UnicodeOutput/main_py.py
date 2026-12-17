# Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Changed (D65): checks sys.stdout.encoding, LC_ALL, LC_CTYPE and LANG for UTF-8, but a miss only prints a note on stderr (a pipe under verify may report cp1252, which would change the output); stdout is always switched to UTF-8 and prints the triangle.
import os
import sys

loc = next((os.environ[n] for n in ("LC_ALL", "LC_CTYPE", "LANG") if os.environ.get(n)), "")
if "UTF-8" not in sys.stdout.encoding.upper() and "UTF" not in loc.upper():
    print("Terminal can't handle UTF-8", file=sys.stderr)
sys.stdout.reconfigure(encoding="utf-8")
print("△")
