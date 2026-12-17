# Original example from this collection (not a Rosetta Code task): miniMiner
# Transliterated from main_py.py.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo's standard library has no SHA-256, so this file holds a small one (one block per message,
# enough for "Rosetta code" + a decimal nonce and for the 32-byte first digest).

# 1 zero -> average guesses req'd = 16
# 2 zero -> average guesses req'd = 295
# 3 zero -> average guesses req'd = 8,362
# 4 zero -> average guesses req'd = 23,109
# 5 zero -> average guesses req'd = 1,860,936
# 6 zero -> average guesses req'd = 6,085,416
# 7 zero -> average guesses req'd = 442,079,530
# 8 zero -> average guesses req'd = 4,294,967,296


def make_k() -> List[UInt32]:
    var k: List[UInt32] = [
        0x428A2F98, 0x71374491, 0xB5C0FBCF, 0xE9B5DBA5, 0x3956C25B, 0x59F111F1, 0x923F82A4, 0xAB1C5ED5,
        0xD807AA98, 0x12835B01, 0x243185BE, 0x550C7DC3, 0x72BE5D74, 0x80DEB1FE, 0x9BDC06A7, 0xC19BF174,
        0xE49B69C1, 0xEFBE4786, 0x0FC19DC6, 0x240CA1CC, 0x2DE92C6F, 0x4A7484AA, 0x5CB0A9DC, 0x76F988DA,
        0x983E5152, 0xA831C66D, 0xB00327C8, 0xBF597FC7, 0xC6E00BF3, 0xD5A79147, 0x06CA6351, 0x14292967,
        0x27B70A85, 0x2E1B2138, 0x4D2C6DFC, 0x53380D13, 0x650A7354, 0x766A0ABB, 0x81C2C92E, 0x92722C85,
        0xA2BFE8A1, 0xA81A664B, 0xC24B8B70, 0xC76C51A3, 0xD192E819, 0xD6990624, 0xF40E3585, 0x106AA070,
        0x19A4C116, 0x1E376C08, 0x2748774C, 0x34B0BCB5, 0x391C0CB3, 0x4ED8AA4A, 0x5B9CCA4F, 0x682E6FF3,
        0x748F82EE, 0x78A5636F, 0x84C87814, 0x8CC70208, 0x90BEFFFA, 0xA4506CEB, 0xBEF9A3F7, 0xC67178F2,
    ]
    return k^


@always_inline
def rotr(x: UInt32, n: UInt32) -> UInt32:
    return (x >> n) | (x << (UInt32(32) - n))


def compress(k: List[UInt32], mut w: List[UInt32], mut out: List[UInt32]):
    # w holds the 16 message words on entry (64 slots); out receives the 8 state words.
    for t in range(16, 64):
        var s0 = rotr(w[t - 15], 7) ^ rotr(w[t - 15], 18) ^ (w[t - 15] >> 3)
        var s1 = rotr(w[t - 2], 17) ^ rotr(w[t - 2], 19) ^ (w[t - 2] >> 10)
        w[t] = w[t - 16] + s0 + w[t - 7] + s1
    var a: UInt32 = 0x6A09E667
    var b: UInt32 = 0xBB67AE85
    var c: UInt32 = 0x3C6EF372
    var d: UInt32 = 0xA54FF53A
    var e: UInt32 = 0x510E527F
    var f: UInt32 = 0x9B05688C
    var g: UInt32 = 0x1F83D9AB
    var h: UInt32 = 0x5BE0CD19
    for t in range(64):
        var s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)
        var ch = (e & f) ^ (~e & g)
        var t1 = h + s1 + ch + k[t] + w[t]
        var s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)
        var maj = (a & b) ^ (a & c) ^ (b & c)
        var t2 = s0 + maj
        h = g
        g = f
        f = e
        e = d + t1
        d = c
        c = b
        b = a
        a = t1 + t2
    out[0] = a + 0x6A09E667
    out[1] = b + 0xBB67AE85
    out[2] = c + 0x3C6EF372
    out[3] = d + 0xA54FF53A
    out[4] = e + 0x510E527F
    out[5] = f + 0x9B05688C
    out[6] = g + 0x1F83D9AB
    out[7] = h + 0x5BE0CD19


def starts_with_hex_zeros(digest: List[UInt32], count: Int) -> Bool:
    # True when the first `count` hex digits of the digest are '0' (difficulty is all zeros).
    for i in range(count):
        var word = digest[i // 8]
        var nibble = (word >> UInt32(28 - 4 * (i % 8))) & 0xF
        if nibble != 0:
            return False
    return True


def mine(
    text: String, zeros: Int, start_nonce: Int, step_by: Int, limit: Int
) -> Optional[Int]:
    var k = make_k()
    var w = List[UInt32](length=64, fill=0)
    var first = List[UInt32](length=8, fill=0)
    var second = List[UInt32](length=8, fill=0)
    var prefix = List[UInt8]()
    for b in text.as_bytes():
        prefix.append(b)
    var buf = List[UInt8](length=64, fill=0)
    var nonce = start_nonce
    while nonce < limit:
        # Input: text followed by the decimal nonce, padded to one 64-byte block.
        var n = len(prefix)
        for i in range(n):
            buf[i] = prefix[i]
        var digits = 1
        var tmp = nonce
        while tmp >= 10:
            tmp //= 10
            digits += 1
        tmp = nonce
        for i in range(digits):
            buf[n + digits - 1 - i] = UInt8(48 + tmp % 10)
            tmp //= 10
        var length = n + digits
        buf[length] = 0x80
        for i in range(length + 1, 64):
            buf[i] = 0
        var bits = length * 8
        buf[62] = UInt8((bits >> 8) & 0xFF)
        buf[63] = UInt8(bits & 0xFF)
        for i in range(16):
            w[i] = (
                (UInt32(buf[4 * i]) << 24)
                | (UInt32(buf[4 * i + 1]) << 16)
                | (UInt32(buf[4 * i + 2]) << 8)
                | UInt32(buf[4 * i + 3])
            )
        compress(k, w, first)

        # Second hash over the 32 raw bytes of the first digest.
        for i in range(8):
            w[i] = first[i]
        w[8] = 0x80000000
        for i in range(9, 15):
            w[i] = 0
        w[15] = 256
        compress(k, w, second)

        if starts_with_hex_zeros(second, zeros):
            return nonce
        nonce += step_by
    return None


def main() raises:
    var text = "Rosetta code"
    var zeros = 6  # difficulty "000000"
    var range_limit = 13000000

    # PASS 1: EVEN
    print("Starting PASS 1: Even numbers only...")
    var result = mine(text, zeros, 0, 2, range_limit)
    if result:
        print("Success! Found in Even Pass. Nonce:", result.value())
        return

    # PASS 2: ODD
    print("Even Pass failed. Starting PASS 2: Odd numbers only...")
    result = mine(text, zeros, 1, 2, range_limit)
    if result:
        print("Success! Found in Odd Pass. Nonce:", result.value())
        return

    print("No hash found within the range 0-" + String(range_limit))
