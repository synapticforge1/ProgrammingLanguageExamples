# Rosetta Code: Convert seconds to compound duration - https://rosettacode.org/wiki/Convert_seconds_to_compound_duration
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def duration(seconds_in: Int) -> String:
    var seconds = seconds_in
    var t: List[Int] = []
    var dms: List[Int] = [60, 60, 24, 7]
    for dm in dms:
        t.append(seconds % dm)
        seconds = seconds // dm
    t.append(seconds)
    var units: List[String] = ["wk", "d", "hr", "min", "sec"]
    var parts: List[String] = []
    for i in range(5):
        var num = t[4 - i]
        if num != 0:
            parts.append(String(num) + " " + units[i])
    return ", ".join(parts)


def main() raises:
    var tests: List[Int] = [7259, 86400, 6000000]
    for seconds in tests:
        var s = String(seconds)
        print(" " * (7 - s.byte_length()) + s + " sec = " + duration(seconds))
