# Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo's standard library has no SHA-256, so sha256() below is written by hand (FIPS 180-4).

from std.sys import argv


def round_constants() -> List[UInt32]:
    return [
        0x428A2F98, 0x71374491, 0xB5C0FBCF, 0xE9B5DBA5, 0x3956C25B, 0x59F111F1, 0x923F82A4, 0xAB1C5ED5,
        0xD807AA98, 0x12835B01, 0x243185BE, 0x550C7DC3, 0x72BE5D74, 0x80DEB1FE, 0x9BDC06A7, 0xC19BF174,
        0xE49B69C1, 0xEFBE4786, 0x0FC19DC6, 0x240CA1CC, 0x2DE92C6F, 0x4A7484AA, 0x5CB0A9DC, 0x76F988DA,
        0x983E5152, 0xA831C66D, 0xB00327C8, 0xBF597FC7, 0xC6E00BF3, 0xD5A79147, 0x06CA6351, 0x14292967,
        0x27B70A85, 0x2E1B2138, 0x4D2C6DFC, 0x53380D13, 0x650A7354, 0x766A0ABB, 0x81C2C92E, 0x92722C85,
        0xA2BFE8A1, 0xA81A664B, 0xC24B8B70, 0xC76C51A3, 0xD192E819, 0xD6990624, 0xF40E3585, 0x106AA070,
        0x19A4C116, 0x1E376C08, 0x2748774C, 0x34B0BCB5, 0x391C0CB3, 0x4ED8AA4A, 0x5B9CCA4F, 0x682E6FF3,
        0x748F82EE, 0x78A5636F, 0x84C87814, 0x8CC70208, 0x90BEFFFA, 0xA4506CEB, 0xBEF9A3F7, 0xC67178F2,
    ]



def rotr(x: UInt32, n: UInt32) -> UInt32:
    return (x >> n) | (x << (32 - n))


def sha256(data: List[UInt8]) -> List[UInt8]:
    var h: List[UInt32] = [
        0x6A09E667, 0xBB67AE85, 0x3C6EF372, 0xA54FF53A,
        0x510E527F, 0x9B05688C, 0x1F83D9AB, 0x5BE0CD19,
    ]
    var msg = data.copy()
    var bit_len = UInt64(len(data)) * 8
    msg.append(0x80)
    while len(msg) % 64 != 56:
        msg.append(0)
    for i in range(8):
        msg.append(UInt8((bit_len >> UInt64(56 - 8 * i)) & 0xFF))

    var k = round_constants()
    var w = List[UInt32](length=64, fill=0)
    for off in range(0, len(msg), 64):
        for i in range(16):
            var j = off + 4 * i
            w[i] = (
                (UInt32(msg[j]) << 24)
                | (UInt32(msg[j + 1]) << 16)
                | (UInt32(msg[j + 2]) << 8)
                | UInt32(msg[j + 3])
            )
        for i in range(16, 64):
            var s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >> 3)
            var s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >> 10)
            w[i] = w[i - 16] + s0 + w[i - 7] + s1
        var a = h[0]
        var b = h[1]
        var c = h[2]
        var d = h[3]
        var e = h[4]
        var f = h[5]
        var g = h[6]
        var hh = h[7]
        for i in range(64):
            var S1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)
            var ch = (e & f) ^ (~e & g)
            var t1 = hh + S1 + ch + k[i] + w[i]
            var S0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)
            var maj = (a & b) ^ (a & c) ^ (b & c)
            var t2 = S0 + maj
            hh = g
            g = f
            f = e
            e = d + t1
            d = c
            c = b
            b = a
            a = t1 + t2
        h[0] += a
        h[1] += b
        h[2] += c
        h[3] += d
        h[4] += e
        h[5] += f
        h[6] += g
        h[7] += hh

    var out = List[UInt8]()
    for i in range(8):
        for k in range(4):
            out.append(UInt8((h[i] >> UInt32(24 - 8 * k)) & 0xFF))
    return out^


def hex_of(d: List[UInt8]) -> String:
    var digits = "0123456789abcdef"
    var s = String()
    for b in d:
        s += String(digits[byte=Int(b >> 4) : Int(b >> 4) + 1])
        s += String(digits[byte=Int(b & 15) : Int(b & 15) + 1])
    return s


struct Node(Copyable, Movable):
    var level: Int
    var digest: List[UInt8]

    def __init__(out self, level: Int, var digest: List[UInt8]):
        self.level = level
        self.digest = digest^


def combine(a: Node, b: Node, level: Int) -> Node:
    var cat = a.digest.copy()
    cat.extend(b.digest.copy())
    return Node(level, sha256(cat))


def main() raises:
    var filename = String("rsc/title.png")
    var args = argv()
    if len(args) > 1:
        filename = String(args[1])
    var block_size = 1024

    var data: List[UInt8]
    with open(filename, "r") as f:
        data = f.read_bytes()

    var stack = List[Node]()
    var pos = 0
    while pos < len(data):
        var end = min(pos + block_size, len(data))
        var block = List[UInt8]()
        for i in range(pos, end):
            block.append(data[i])
        stack.append(Node(0, sha256(block)))
        pos = end

        while len(stack) >= 2 and stack[len(stack) - 2].level == stack[len(stack) - 1].level:
            var merged = combine(
                stack[len(stack) - 2], stack[len(stack) - 1], stack[len(stack) - 2].level + 1
            )
            _ = stack.pop()
            _ = stack.pop()
            stack.append(merged^)

    # Finalize the Merkle tree
    while len(stack) > 1:
        var al = stack[len(stack) - 2].level
        var bl = stack[len(stack) - 1].level
        var merged = combine(stack[len(stack) - 2], stack[len(stack) - 1], max(al, bl) + 1)
        _ = stack.pop()
        _ = stack.pop()
        stack.append(merged^)

    if len(stack) > 0:
        print(hex_of(stack[0].digest))
