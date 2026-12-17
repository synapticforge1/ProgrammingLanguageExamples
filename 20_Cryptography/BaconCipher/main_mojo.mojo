# Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

# Bacon's cipher codes: index 0-25 = 'a'..'z', index 26 = any non-letter
def make_codes() -> List[String]:
    var codes: List[String] = [
        "AAAAA", "AAAAB", "AAABA", "AAABB", "AABAA", "AABAB", "AABBA", "AABBB",
        "ABAAA", "ABAAB", "ABABA", "ABABB", "ABBAA", "ABBAB", "ABBBA", "ABBBB",
        "BAAAA", "BAAAB", "BAABA", "BAABB", "BABAA", "BABAB", "BABBA", "BABBB",
        "BBAAA", "BBAAB", "BBBAA",
    ]
    return codes^

def encode(plain_text: String, message: String) -> String:
    var CODES = make_codes()
    var et = String()
    for b in plain_text.lower().as_bytes():
        var c = Int(b)
        if c >= 97 and c <= 122:
            et += CODES[c - 97]
        else:
            et += CODES[26]
    var et_bytes = et.as_bytes()
    var out = String()
    var count = 0
    for b in message.lower().as_bytes():
        var c = Int(b)
        if c >= 97 and c <= 122:
            if et_bytes[count] == 65:  # 'A'
                out += chr(c)
            else:
                out += chr(c - 32)
            count += 1
            if count == len(et_bytes):
                break
        else:
            out += chr(c)
    return out

def decode(message: String) -> String:
    var CODES = make_codes()
    var et = String()
    for b in message.as_bytes():
        var c = Int(b)
        if c >= 97 and c <= 122:
            et += "A"
        elif c >= 65 and c <= 90:
            et += "B"
    var out = String()
    var i = 0
    while i + 5 <= et.byte_length():
        var quintet = String(et[byte=i : i + 5])
        for k in range(len(CODES)):
            if CODES[k] == quintet:
                if k == 26:
                    out += " "
                else:
                    out += chr(97 + k)
                break
        i += 5
    return out

def main() raises:
    var plain_text = "the quick brown fox jumps over the lazy dog"
    var message = (
        "bacon's cipher is a method of steganography created by francis bacon. "
        "this task is to implement a program for encryption and decryption of "
        "plaintext using the simple alphabet of the baconian cipher or some "
        "other kind of representation of this alphabet (make anything signify anything). "
        "the baconian alphabet may optionally be extended to encode all lower "
        "case characters individually and/or adding a few punctuation characters "
        "such as the space."
    )
    var cipher_text = encode(plain_text, message)
    print("Cipher text ->\n" + cipher_text)
    var decoded_text = decode(cipher_text)
    print("\nHidden text ->\n" + decoded_text)
