# Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Same fixed minstd shuffle (D18) of Python's string.printable, which Mojo lacks, so it is built byte by byte here.


def printable_bytes() -> List[UInt8]:
    var out = List[UInt8]()
    for c in range(48, 58):  # digits
        out.append(UInt8(c))
    for c in range(97, 123):  # lowercase
        out.append(UInt8(c))
    for c in range(65, 91):  # uppercase
        out.append(UInt8(c))
    for c in range(33, 48):  # punctuation, in ASCII order
        out.append(UInt8(c))
    for c in range(58, 65):
        out.append(UInt8(c))
    for c in range(91, 97):
        out.append(UInt8(c))
    for c in range(123, 127):
        out.append(UInt8(c))
    for c in [32, 9, 10, 13, 11, 12]:  # whitespace
        out.append(UInt8(c))
    return out^


def index_of(chars: List[UInt8], b: UInt8) -> Int:
    for i in range(len(chars)):
        if chars[i] == b:
            return i
    return -1


def minstd_shuffle(chars: List[UInt8]) -> List[UInt8]:
    var out = chars.copy()
    var state = 1
    var i = len(out) - 1
    while i > 0:
        state = state * 48271 % 2147483647
        var j = state % (i + 1)
        var t = out[i]
        out[i] = out[j]
        out[j] = t
        i -= 1
    return out^


def encode(text: String, printable: List[UInt8], key: List[UInt8]) -> String:
    var out = List[UInt8]()
    for b in text.as_bytes():
        out.append(key[index_of(printable, b)])
    return String(unsafe_from_utf8=out)


def decode(text: String, printable: List[UInt8], key: List[UInt8]) -> String:
    var out = List[UInt8]()
    for b in text.as_bytes():
        out.append(printable[index_of(key, b)])
    return String(unsafe_from_utf8=out)


def main():
    var printable = printable_bytes()
    var key = minstd_shuffle(printable)
    var key_str = String(unsafe_from_utf8=key)
    var original = "A simple example."
    var encoded = encode(original, printable, key)
    var decoded = decode(encoded, printable, key)
    print("The original is:", original)
    print("Encoding it with the key:", key_str)
    print("Gives:", encoded)
    print("Decoding it by the same key gives:", decoded)
