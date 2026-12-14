# Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import unicodedata
import sys

def utf8_encode(code_point):
    return chr(code_point).encode('utf-8')

def utf8_decode(bytes_):
    return ord(bytes_.decode('utf-8'))

def encodeDecode():
    code_points = [0x0041, 0x00F6, 0x0416, 0x20AC, 0x1D11E]
    print("Char  Name                                 Unicode  UTF-8         Decoded")
    for code_point in code_points:
        n = 4 if code_point <= 0xFFFF else 5
        char = chr(code_point)
        name = unicodedata.name(char, "")
        print(f"{char:<{n}}  {name:<35}  U+{code_point:05X}  ", end="", flush=True)
        bytes_ = utf8_encode(code_point)
        s = " ".join(f"{b:02X}" for b in bytes_)
        decoded = utf8_decode(bytes_)
        m = 12 if decoded <= 0xFFFF else 11
        print(f"{s:<{m}}  {chr(decoded)}", flush=True)

if __name__ == "__main__":
    sys.stdout.reconfigure(encoding='utf-8')
    encodeDecode()