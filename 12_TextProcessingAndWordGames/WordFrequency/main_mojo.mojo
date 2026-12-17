# Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no regex library, so \w+ is replaced by a hand-written test: ASCII letters, digits, underscore and the
# Latin letters U+00C0..U+024F (minus x and division signs) are word characters, which covers every word in this text.
from std.collections import Dict


def is_word_char(c: Int) -> Bool:
    if c >= 48 and c <= 57:
        return True
    if c >= 65 and c <= 90:
        return True
    if c >= 97 and c <= 122:
        return True
    if c == 95:
        return True
    return c >= 0xC0 and c <= 0x24F and c != 0xD7 and c != 0xF7


def pad_left(s: String, width: Int) -> String:
    var n = len(s.codepoints())
    var out = String()
    for _ in range(width - n):
        out += " "
    out += s
    return out


def main() raises:
    var n = 10
    var text: String
    with open("rsc/les_mis_135-0.txt", "r") as f:
        text = f.read()
    text = text.lower()

    var index = Dict[String, Int]()
    var words = List[String]()
    var counts = List[Int]()
    var cur = String()
    for cp in text.codepoints():
        if is_word_char(Int(cp.to_u32())):
            cur += String(cp)
        elif cur.byte_length() > 0:
            var i = index.get(cur, -1)
            if i < 0:
                index[cur] = len(words)
                words.append(cur)
                counts.append(1)
            else:
                counts[i] += 1
            cur = String()
    if cur.byte_length() > 0:
        var i = index.get(cur, -1)
        if i < 0:
            index[cur] = len(words)
            words.append(cur)
            counts.append(1)
        else:
            counts[i] += 1

    print(pad_left("WORD", 10), pad_left("COUNT", 6))
    # n selection passes; ties keep first-seen order (like Counter.most_common)
    var used = List[Bool]()
    for _ in range(len(words)):
        used.append(False)
    for _ in range(n):
        var best = -1
        for i in range(len(words)):
            if not used[i] and (best < 0 or counts[i] > counts[best]):
                best = i
        used[best] = True
        print(pad_left(words[best], 10), pad_left(String(counts[best]), 6))
