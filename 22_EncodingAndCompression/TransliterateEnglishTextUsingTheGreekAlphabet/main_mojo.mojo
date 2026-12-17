# Rosetta Code: Transliterate English text using the Greek alphabet - https://rosettacode.org/wiki/Transliterate_English_text_using_the_Greek_alphabet
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no regex library: the alternation is a first-match scan over the key list in the same order as the Python
# dict, and the final-sigma rule (sigma before a non-letter becomes the final form) is applied while scanning.


def is_letter(b: UInt8) -> Bool:
    return (b >= 65 and b <= 90) or (b >= 97 and b <= 122)


def main() raises:
    var keys: List[String] = [
        "ch", "th", "ps", "ph", "Ch", "Th", "Ps", "Ph", "ee", "ck", "rh", "kh",
        "Kh", "oo", "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l",
        "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z",
        "D", "F", "G", "J", "L", "P", "Q", "R", "S", "Y", "W", "X",
        "A", "B", "C", "E", "H", "I", "K", "M", "N", "O", "T", "U", "V", "Z",
    ]
    var vals: List[String] = [
        "χ", "θ", "ψ", "φ", "Χ", "Θ", "Ψ", "Φ", "η", "κ", "ρ", "χ",
        "Χ", "ω", "α", "β", "κ", "δ", "ε", "φ", "γ", "η", "ι", "ι", "κ", "λ",
        "μ", "ν", "ο", "π", "κ", "ρ", "σ", "τ", "υ", "β", "ω", "ξ", "υ", "ζ",
        "Δ", "Φ", "Γ", "Ι", "Λ", "Π", "Κ", "Ρ", "Σ", "Υ", "Ω", "Ξ",
        "Α", "Β", "Κ", "Ε", "Η", "Ι", "Κ", "Μ", "Ν", "Ο", "Τ", "Υ", "Β", "Ζ",
    ]
    var english = (
        "I was looking at some rhododendrons in my back garden,\n"
        "dressed in my khaki shorts, when the telephone rang.\n"
        "As I answered it, I cheerfully glimpsed that the July sun\n"
        "caused a fragment of black pine wax to ooze on the velvet quilt\n"
        "laying in my patio."
    )
    var src = english.as_bytes()
    var n = len(src)
    var out = String()
    var i = 0
    while i < n:
        var matched = False
        for k in range(len(keys)):
            var key_bytes = keys[k].as_bytes()
            var kl = len(key_bytes)
            if i + kl <= n:
                var same = True
                for j in range(kl):
                    if src[i + j] != key_bytes[j]:
                        same = False
                        break
                if same:
                    if keys[k] == "s" and (i + 1 >= n or not is_letter(src[i + 1])):
                        out += "ς"
                    else:
                        out += vals[k]
                    i += kl
                    matched = True
                    break
        if not matched:
            out += chr(Int(src[i]))
            i += 1
    print(out)
