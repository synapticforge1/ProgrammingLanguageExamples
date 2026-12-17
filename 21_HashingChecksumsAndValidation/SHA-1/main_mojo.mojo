# Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo's standard library has no hashlib, so SHA-1 (FIPS 180-4) is implemented by hand.


def rotl(x: UInt32, n: UInt32) -> UInt32:
    return (x << n) | (x >> (UInt32(32) - n))


def sha1_hex(data: List[UInt8]) -> String:
    var h0: UInt32 = 0x67452301
    var h1: UInt32 = 0xEFCDAB89
    var h2: UInt32 = 0x98BADCFE
    var h3: UInt32 = 0x10325476
    var h4: UInt32 = 0xC3D2E1F0

    var msg = data.copy()
    var bit_len = UInt64(len(data)) * 8
    msg.append(0x80)
    while len(msg) % 64 != 56:
        msg.append(0)
    for i in range(8):
        msg.append(UInt8((bit_len >> UInt64(56 - 8 * i)) & 0xFF))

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
            w.append(rotl(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1))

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
            var temp = rotl(a, 5) + f + e + k + w[i]
            e = d
            d = c
            c = rotl(b, 30)
            b = a
            a = temp
        h0 += a
        h1 += b
        h2 += c
        h3 += d
        h4 += e

    var digits = "0123456789abcdef"
    var hs: List[UInt32] = [h0, h1, h2, h3, h4]
    var out = String()
    for j in range(len(hs)):
        for s in range(8):
            var nib = Int((hs[j] >> UInt32(28 - 4 * s)) & 0xF)
            out += String(digits[byte=nib : nib + 1])
    return out


def main() raises:
    var text = "Ars longa, vita brevis"
    var data = List[UInt8]()
    for b in text.as_bytes():
        data.append(b)
    print(sha1_hex(data))
