# Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no urllib: each UTF-8 byte that is not 0-9, A-Z or a-z is percent-encoded by hand (task rule).

def encode(url: String) -> String:
    comptime HEX = "0123456789ABCDEF"
    var hex = HEX.as_bytes()
    var out = String()
    for b in url.as_bytes():
        var v = Int(b)
        if (v >= 48 and v <= 57) or (v >= 65 and v <= 90) or (v >= 97 and v <= 122):
            out += chr(v)
        else:
            out += "%"
            out += chr(Int(hex[v >> 4]))
            out += chr(Int(hex[v & 15]))
    return out

def main():
    var urls: List[String] = ["http://foo bar/", "Hello, World! ~-._*'()+ é€"]
    for url in urls:
        print(encode(url))
