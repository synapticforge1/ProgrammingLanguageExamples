# Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def is_digit_start(s: String) -> Bool:
    var b = s.as_bytes()
    return b[0] >= 48 and b[0] <= 57


def nextfrom(mut wheel: Dict[String, List[String]], start: String) raises -> String:
    var name = start
    while True:
        var vals = wheel[name].copy()
        var nxt = vals[0]
        var rotated = List[String]()
        for i in range(1, len(vals)):
            rotated.append(vals[i])
        rotated.append(vals[0])
        wheel[name] = rotated^
        if is_digit_start(nxt):
            return nxt
        name = nxt
    return String("")


def main() raises:
    var groups: List[String] = [
        "A: 1 2 3",
        "A: 1 B 2; B: 3 4",
        "A: 1 D D; D: 6 7 8",
        "A: 1 B C; B: 3 4; C: 5 B",
    ]
    for group in groups:
        print("Intersecting Number Wheel group:\n  " + group)
        var wheel = Dict[String, List[String]]()
        var first = String("")
        for part in group.split(";"):
            var toks = List[String]()
            for t in String(part).split():
                toks.append(String(t))
            var nm = toks[0]
            var name = String(nm[byte=0 : nm.byte_length() - 1])
            var values = List[String]()
            for i in range(1, len(toks)):
                values.append(toks[i])
            wheel[name] = values^
            if first.byte_length() == 0:
                first = name
        var out = List[String]()
        for _ in range(20):
            out.append(nextfrom(wheel, first))
        print("  Generates:\n    " + " ".join(out) + " ...\n")
