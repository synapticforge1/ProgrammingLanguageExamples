# Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no Unicode name database (unicodedata), so the five character names are listed in the program.


def pad(s: String, width: Int) -> String:
    var out = s
    var n = len(s.codepoints())
    while n < width:
        out += " "
        n += 1
    return out


def utf8_encode(code_point: Int) -> List[UInt8]:
    var out = List[UInt8]()
    for b in chr(code_point).as_bytes():
        out.append(b)
    return out^


def utf8_decode(bytes_: List[UInt8]) raises -> Int:
    var s = String(unsafe_from_utf8=bytes_)
    for cp in s.codepoints():
        return Int(cp.to_u32())
    return 0


def hex_pad(v: Int, width: Int) -> String:
    # Python {:0<width>X}: hex() gives "0xff"; no format spec, so zero-pad by hand.
    var h = hex(v).upper()
    var s = String(h[byte=2:])
    while s.byte_length() < width:
        s = "0" + s
    return s


def name_of(code_point: Int) -> String:
    if code_point == 0x41:
        return "LATIN CAPITAL LETTER A"
    if code_point == 0xF6:
        return "LATIN SMALL LETTER O WITH DIAERESIS"
    if code_point == 0x416:
        return "CYRILLIC CAPITAL LETTER ZHE"
    if code_point == 0x20AC:
        return "EURO SIGN"
    if code_point == 0x1D11E:
        return "MUSICAL SYMBOL G CLEF"
    return ""


def main() raises:
    var code_points: List[Int] = [0x0041, 0x00F6, 0x0416, 0x20AC, 0x1D11E]
    print("Char  Name                                 Unicode  UTF-8         Decoded")
    for code_point in code_points:
        var n = 4 if code_point <= 0xFFFF else 5
        var ch = chr(code_point)
        var line = pad(ch, n) + "  " + pad(name_of(code_point), 35) + "  U+" + hex_pad(code_point, 5) + "  "
        var bytes_ = utf8_encode(code_point)
        var parts = List[String]()
        for b in bytes_:
            parts.append(hex_pad(Int(b), 2))
        var s = " ".join(parts)
        var decoded = utf8_decode(bytes_)
        var m = 12 if decoded <= 0xFFFF else 11
        print(line + pad(s, m) + "  " + chr(decoded))
