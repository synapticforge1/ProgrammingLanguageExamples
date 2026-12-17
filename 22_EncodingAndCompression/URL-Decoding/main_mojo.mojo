# Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo has no URL library, so unquote is written by hand: %XX bytes are collected and decoded as UTF-8.


def hex_val(b: UInt8) -> Int:
    if b >= 48 and b <= 57:
        return Int(b) - 48
    if b >= 65 and b <= 70:
        return Int(b) - 55
    if b >= 97 and b <= 102:
        return Int(b) - 87
    return -1


def unquote(s: String) -> String:
    var src = s.as_bytes()
    var out = List[UInt8]()
    var i = 0
    var n = len(src)
    while i < n:
        var c = src[i]
        if c == 37 and i + 2 <= n - 1:
            var h = hex_val(src[i + 1])
            var l = hex_val(src[i + 2])
            if h >= 0 and l >= 0:
                out.append(UInt8(h * 16 + l))
                i += 3
                continue
        out.append(c)
        i += 1
    return String(unsafe_from_utf8=out)


def main() raises:
    var tests: List[String] = [
        "http%3A%2F%2Ffoo%20bar%2F",
        "google.com/search?q=%60Abdu%27l-Bah%C3%A1",
        "%25%32%35",
    ]
    for t in tests:
        print(unquote(t))
