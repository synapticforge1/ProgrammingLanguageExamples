# Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def caesar(s: String, key: Int = 13, decode: Bool = False) -> String:
    var k = key
    if decode:
        k = 26 - k
    k = k % 26
    var out = List[UInt8]()
    for b in s.as_bytes():
        var c = Int(b)
        if c >= 65 and c <= 90:
            c = 65 + (c - 65 + k) % 26
        elif c >= 97 and c <= 122:
            c = 97 + (c - 97 + k) % 26
        out.append(UInt8(c))
    return String(unsafe_from_utf8=out)


def main():
    # The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
    print(caesar("HI", 2))
    print(caesar("HI", 20))

    var msg = "The quick brown fox jumped over the lazy dogs"
    print(msg)
    var enc = caesar(msg, 11)
    print(enc)
    print(caesar(enc, 11, decode=True))
