# Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

def get_code(c: String) -> String:
    var code_map: Dict[String, String] = {
        "B": "1", "F": "1", "P": "1", "V": "1",
        "C": "2", "G": "2", "J": "2", "K": "2", "Q": "2", "S": "2", "X": "2", "Z": "2",
        "D": "3", "T": "3",
        "L": "4",
        "M": "5", "N": "5",
        "R": "6",
        "H": "-", "W": "-",
    }
    return code_map.get(c, "")

def soundex(s: String) -> String:
    if s.byte_length() == 0:
        return ""
    var chars = List[String]()
    for cp in s.codepoints():
        chars.append(String(cp).upper())
    var result = chars[0]
    var prev = get_code(result)
    var count = 1
    for i in range(1, len(chars)):
        if count == 4:
            break
        var curr = get_code(chars[i])
        if curr != "" and curr != "-" and curr != prev:
            result += curr
            count += 1
        if curr != "-":
            prev = curr
    while result.byte_length() < 4:
        result += "0"
    return String(result[byte=0:4])

def main() raises:
    var names: List[String] = ["Ashcraft", "Ashcroft", "Gauss", "Ghosh", "Hilbert", "Heilbronn", "Lee", "Lloyd", "Moses", "Pfister", "Robert", "Rupert", "Rubin", "Tymczak", "Soundex", "Example"]
    var codes: List[String] = ["A261", "A261", "G200", "G200", "H416", "H416", "L000", "L300", "M220", "P236", "R163", "R163", "R150", "T522", "S532", "E251"]
    for i in range(len(names)):
        var name = names[i]
        var padded = name
        while padded.byte_length() < 9:
            padded += " "
        var ok = "true" if soundex(name) == codes[i] else "false"
        print(padded, "->", codes[i], "->", ok)
