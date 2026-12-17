# Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo's standard library has no MD5 (no hashlib), so md5() below is written by hand (RFC 1321).
from std.math import sin


def rol(x: UInt32, n: Int) -> UInt32:
    return (x << UInt32(n)) | (x >> UInt32(32 - n))


def md5(data: List[UInt8]) -> String:
    var shifts: List[Int] = [
        7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22,
        5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20,
        4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23,
        6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21,
    ]
    var k = List[UInt32]()
    for i in range(64):
        k.append(UInt32(abs(sin(Float64(i + 1))) * 4294967296.0))

    var msg = data.copy()
    var bit_len = UInt64(len(data)) * 8
    msg.append(0x80)
    while len(msg) % 64 != 56:
        msg.append(0)
    for i in range(8):
        msg.append(UInt8((bit_len >> UInt64(8 * i)) & 0xFF))

    var a0: UInt32 = 0x67452301
    var b0: UInt32 = 0xEFCDAB89
    var c0: UInt32 = 0x98BADCFE
    var d0: UInt32 = 0x10325476

    for chunk in range(len(msg) // 64):
        var m = List[UInt32]()
        for i in range(16):
            var p = chunk * 64 + i * 4
            m.append(
                UInt32(msg[p])
                | (UInt32(msg[p + 1]) << 8)
                | (UInt32(msg[p + 2]) << 16)
                | (UInt32(msg[p + 3]) << 24)
            )
        var a = a0
        var b = b0
        var c = c0
        var d = d0
        for i in range(64):
            var f: UInt32
            var g: Int
            if i < 16:
                f = (b & c) | ((~b) & d)
                g = i
            elif i < 32:
                f = (d & b) | ((~d) & c)
                g = (5 * i + 1) % 16
            elif i < 48:
                f = b ^ c ^ d
                g = (3 * i + 5) % 16
            else:
                f = c ^ (b | (~d))
                g = (7 * i) % 16
            f = f + a + k[i] + m[g]
            a = d
            d = c
            c = b
            b = b + rol(f, shifts[i])
        a0 += a
        b0 += b
        c0 += c
        d0 += d

    var hexd = "0123456789abcdef".as_bytes()
    var out = String()
    var hs: List[UInt32] = [a0, b0, c0, d0]
    for h in hs:
        for s in range(4):
            var byte = Int((h >> UInt32(8 * s)) & 0xFF)
            out += chr(Int(hexd[byte >> 4]))
            out += chr(Int(hexd[byte & 15]))
    return out


def generate_md5(text: String) -> String:
    var data = List[UInt8]()
    for b in text.as_bytes():
        data.append(b)
    return md5(data)


def main():
    var user_input = "Hello, World!"
    var hashed_output = generate_md5(user_input)
    print("Original Text:", user_input)
    print("MD5 Hash:     ", hashed_output)
