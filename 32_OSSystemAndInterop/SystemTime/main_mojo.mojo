# Rosetta Code: System time - https://rosettacode.org/wiki/System_time
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# python = "3.14.*"
# /// end-conda-script
# Changed (D43): the time goes to stderr (verify ignores stderr); stdout gets one check line computed from the year read.
# Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
# Mojo's stdlib has no calendar or date formatting, so the time comes from Python's time module (D79).
from std.python import Python
from std.sys import stderr


def main() raises:
    var time = Python.import_module("time")
    var utc = time.gmtime()
    print(time.strftime("%Y-%m-%d %H:%M:%S UTC", utc), file=stderr)
    var year = Int(py=utc.tm_year)
    print("System time read: year >= 2025:", "true" if year >= 2025 else "false")
