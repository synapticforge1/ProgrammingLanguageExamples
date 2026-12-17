# Original example from this collection (not a Rosetta Code task): SHA1Vault
# Transliterated from main_py.py.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo's standard library has no SHA-1, so sha1() below is written by hand (FIPS 180-4).
from std.sys import argv


def rol(x: UInt32, n: UInt32) -> UInt32:
    return (x << n) | (x >> (32 - n))


def sha1(data: List[UInt8]) -> List[UInt8]:
    var msg = data.copy()
    var bit_len = UInt64(len(data)) * 8
    msg.append(0x80)
    while len(msg) % 64 != 56:
        msg.append(0)
    for i in range(8):
        msg.append(UInt8((bit_len >> UInt64(56 - 8 * i)) & 0xFF))

    var h0: UInt32 = 0x67452301
    var h1: UInt32 = 0xEFCDAB89
    var h2: UInt32 = 0x98BADCFE
    var h3: UInt32 = 0x10325476
    var h4: UInt32 = 0xC3D2E1F0

    for chunk in range(len(msg) // 64):
        var w = List[UInt32]()
        for i in range(16):
            var b = chunk * 64 + i * 4
            w.append(
                (UInt32(msg[b]) << 24)
                | (UInt32(msg[b + 1]) << 16)
                | (UInt32(msg[b + 2]) << 8)
                | UInt32(msg[b + 3])
            )
        for i in range(16, 80):
            w.append(rol(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1))
        var a = h0
        var b = h1
        var c = h2
        var d = h3
        var e = h4
        for i in range(80):
            var f: UInt32
            var k: UInt32
            if i < 20:
                f = (b & c) | ((~b) & d)
                k = 0x5A827999
            elif i < 40:
                f = b ^ c ^ d
                k = 0x6ED9EBA1
            elif i < 60:
                f = (b & c) | (b & d) | (c & d)
                k = 0x8F1BBCDC
            else:
                f = b ^ c ^ d
                k = 0xCA62C1D6
            var t = rol(a, 5) + f + e + k + w[i]
            e = d
            d = c
            c = rol(b, 30)
            b = a
            a = t
        h0 += a
        h1 += b
        h2 += c
        h3 += d
        h4 += e

    var out = List[UInt8]()
    var hs: List[UInt32] = [h0, h1, h2, h3, h4]
    for h in hs:
        for s in range(4):
            out.append(UInt8((h >> UInt32(24 - 8 * s)) & 0xFF))
    return out^


def sha1_xor(data: List[UInt8], key: String) -> List[UInt8]:
    var mask = sha1(List[UInt8](key.as_bytes()))
    var out = List[UInt8]()
    for i in range(len(data)):
        out.append(data[i] ^ mask[i % len(mask)])
    return out^


def to_hex(data: List[UInt8]) -> String:
    var digits = "0123456789abcdef"
    var d = digits.as_bytes()
    var s = String()
    for b in data:
        s += chr(Int(d[Int(b >> 4)]))
        s += chr(Int(d[Int(b & 15)]))
    return s^


def run_vault(text_in: String, key: String) raises:
    var text = String(text_in.strip())
    var encrypted = sha1_xor(List[UInt8](text.as_bytes()), key)
    var hex_out = to_hex(encrypted)
    var decrypted = sha1_xor(encrypted, key)
    print("Message:   " + text)
    print("Encrypted: " + hex_out)
    print("Decrypted: " + String(unsafe_from_utf8=decrypted))


def main() raises:
    var parts = List[String]()
    var args = argv()
    for i in range(1, len(args)):
        var a = String(args[i])
        if a != "run" and not a.endswith(".mojo"):
            parts.append(a)
    if len(parts) > 0:
        run_vault(" ".join(parts), "standard-key")
    else:
        run_vault("Default Secret Message", "standard-key")
