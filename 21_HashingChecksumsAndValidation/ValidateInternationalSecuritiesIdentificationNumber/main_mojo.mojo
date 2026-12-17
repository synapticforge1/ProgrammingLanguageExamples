# Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def is_alpha(c: Int) -> Bool:
    return (c >= 65 and c <= 90) or (c >= 97 and c <= 122)


def is_alnum(c: Int) -> Bool:
    return is_alpha(c) or (c >= 48 and c <= 57)


def check_isin(a: String) raises -> Bool:
    var b = a.as_bytes()
    if len(b) != 12:
        return False
    for i in range(12):
        if not (is_alpha(Int(b[i])) if i < 2 else is_alnum(Int(b[i]))):
            return False
    var s = String()
    for c in a.codepoint_slices():
        s += String(atol(c, 36))
    # Luhn: every second digit from the next-to-last one is doubled (s[-2::-2]); the others are summed (s[::-2]).
    var d = s.as_bytes()
    var total = 0
    var k = len(d) - 1
    while k >= 0:
        total += Int(d[k]) - 48
        k -= 2
    k = len(d) - 2
    while k >= 0:
        var x = 2 * (Int(d[k]) - 48)
        total += x // 10 + x % 10
        k -= 2
    return total % 10 == 0


def main() raises:
    var tests: List[String] = [
        "US0378331005", "US0373831005", "U50378331005", "US03378331005",
        "AU0000XVGZA3", "AU0000VXGZA3", "FR0000988040",
    ]
    var results = List[Bool]()
    for t in tests:
        results.append(check_isin(t))
    print(results)
