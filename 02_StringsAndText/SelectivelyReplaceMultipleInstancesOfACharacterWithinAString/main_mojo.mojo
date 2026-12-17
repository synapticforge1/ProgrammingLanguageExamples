# Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def replacement(c: String, i: Int) -> String:
    # (character, occurrence number) -> replacement; same table as the Python version
    if c == "a":
        if i == 1:
            return "A"
        if i == 2:
            return "B"
        if i == 4:
            return "C"
        if i == 5:
            return "D"
    elif c == "b":
        if i == 1:
            return "E"
    elif c == "r":
        if i == 2:
            return "F"
    return c


def trstring(oldstring: String) -> String:
    var seen = Dict[String, Int]()
    var result = String()
    for cp in oldstring.codepoints():
        var c = String(cp)
        var i = seen.get(c, 0) + 1
        seen[c] = i
        result += replacement(c, i)
    return result


def main():
    print("abracadabra ->", trstring("abracadabra"))
