# Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.collections import Dict

comptime LOCAL_PATH = "rsc/unixdict.txt"
comptime KEYS = "22233344455566677778889999"


def digit_of(b: Int) -> Int:
    # Keypad digit for a lowercase ASCII letter, or -1 for anything else.
    if b >= 97 and b <= 122:
        return Int(KEYS.as_bytes()[b - 97]) - 48
    return -1


def to_number(word: String) -> String:
    # Digit string for word, or "" when it has a character outside a-z.
    var out = String()
    for b in word.as_bytes():
        var d = digit_of(Int(b))
        if d < 0:
            return String()
        out += String(d)
    return out


def main() raises:
    var words: List[String] = []
    with open(LOCAL_PATH, "r") as f:
        for w in f.read().lower().split():
            words.append(String(w))

    print("Read", len(words), "words from '" + LOCAL_PATH + "'")
    var wordset = Dict[String, Bool]()
    var num2words = Dict[String, List[String]]()
    var reject = 0
    for w in words:
        wordset[w] = True
        var n = to_number(w)
        if n.byte_length() == 0:
            reject += 1
            continue
        if n not in num2words:
            num2words[n] = []
        num2words[n].append(w)

    var morethan1 = 0
    var maxper = 0
    for item in num2words.items():
        var c = len(item.value)
        if c > 1:
            morethan1 += 1
        if c > maxper:
            maxper = c

    print()
    print("There are", len(words) - reject, "words in", LOCAL_PATH, "which can be represented by the Textonyms mapping.")
    print("They require", len(num2words), "digit combinations to represent them.")
    print(morethan1, "digit combinations represent Textonyms.")

    if maxper > 0:
        print()
        print("The numbers mapping to the most words map to", maxper, "words each:")
        var best: List[String] = []
        for item in num2words.items():
            if len(item.value) == maxper:
                best.append(item.key)
        sort(best)
        for k in best:
            print("  " + k + " maps to: " + ", ".join(num2words[k]))

    var script: List[String] = ["269", "paw", "home", "12", "9999999999", ""]
    for entry in script:
        print()
        print("Type a number or a word to get the translation and textonyms: " + entry)
        var inp = String(entry.strip()).lower()
        if inp.byte_length() == 0:
            print("Thank you")
            break
        var all_digits = True
        for b in inp.as_bytes():
            if b < 50 or b > 57:
                all_digits = False
        if all_digits:
            if inp in num2words:
                print("  Number " + inp + " has the following textonyms in the dictionary: " + ", ".join(num2words[inp]))
            else:
                print("  Number " + inp + " has no textonyms in the dictionary.")
        else:
            var num = to_number(inp)
            if num.byte_length() > 0:
                var isin = "is" if inp in wordset else "isn't"
                print("  Word " + inp + " " + isin + " in the dictionary and is number " + num + " with textonyms: " + ", ".join(num2words[num]))
            else:
                print("  I don't understand " + repr(inp))
