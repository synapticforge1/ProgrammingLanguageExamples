# Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo 1.2 has no public threads or tasks, so the 26 first letters are searched one after the other on a single
# thread (as main_grain.gr does). The SHA-256 is hand-written (one block, as in main_c.c): the standard library has none.

def rotr(x: UInt32, n: UInt32) -> UInt32:
    return (x >> n) | (x << (UInt32(32) - n))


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


def hex_to_words(h: String) raises -> List[UInt32]:
    var words = List[UInt32]()
    var b = h.as_bytes()
    for i in range(8):
        var v = UInt32(0)
        for j in range(8):
            var c = Int(b[i * 8 + j])
            var d = c - 48 if c <= 57 else c - 87
            v = (v << 4) | UInt32(d)
        words.append(v)
    return words^




def main() raises:
    var k = make_k()
    var hashes: List[String] = [
        "1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad",
        "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b",
        "74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f",
    ]
    var targets = List[UInt32]()
    for h in hashes:
        targets.extend(hex_to_words(h))
    var found: List[String] = ["", "", ""]
    var w = List[UInt32](length=64, fill=UInt32(0))
    var letters = List[UInt32](length=5, fill=UInt32(0))
    for a in range(97, 123):
        letters[0] = UInt32(a)
        for b in range(97, 123):
            letters[1] = UInt32(b)
            for c in range(97, 123):
                letters[2] = UInt32(c)
                for d in range(97, 123):
                    letters[3] = UInt32(d)
                    for e in range(97, 123):
                        letters[4] = UInt32(e)
                        # SHA-256 of the 5-byte message: the padded message is a single 64-byte block.
                        w[0] = (letters[0] << 24) | (letters[1] << 16) | (letters[2] << 8) | letters[3]
                        w[1] = (letters[4] << 24) | 0x800000
                        for i in range(2, 15):
                            w[i] = 0
                        w[15] = 40
                        for i in range(16, 64):
                            var x = w[i - 15]
                            var y = w[i - 2]
                            var s0 = rotr(x, 7) ^ rotr(x, 18) ^ (x >> 3)
                            var s1 = rotr(y, 17) ^ rotr(y, 19) ^ (y >> 10)
                            w[i] = w[i - 16] + s0 + w[i - 7] + s1
                        var va = UInt32(0x6A09E667)
                        var vb = UInt32(0xBB67AE85)
                        var vc = UInt32(0x3C6EF372)
                        var vd = UInt32(0xA54FF53A)
                        var ve = UInt32(0x510E527F)
                        var vf = UInt32(0x9B05688C)
                        var vg = UInt32(0x1F83D9AB)
                        var vh = UInt32(0x5BE0CD19)
                        for i in range(64):
                            var t1 = vh + (rotr(ve, 6) ^ rotr(ve, 11) ^ rotr(ve, 25)) + ((ve & vf) ^ (~ve & vg)) + k[i] + w[i]
                            var t2 = (rotr(va, 2) ^ rotr(va, 13) ^ rotr(va, 22)) + ((va & vb) ^ (va & vc) ^ (vb & vc))
                            vh = vg
                            vg = vf
                            vf = ve
                            ve = vd + t1
                            vd = vc
                            vc = vb
                            vb = va
                            va = t1 + t2
                        var r0 = va + 0x6A09E667
                        for t in range(3):
                            if r0 == targets[t * 8]:
                                if (vb + 0xBB67AE85 == targets[t * 8 + 1]
                                    and vc + 0x3C6EF372 == targets[t * 8 + 2]
                                    and vd + 0xA54FF53A == targets[t * 8 + 3]
                                    and ve + 0x510E527F == targets[t * 8 + 4]
                                    and vf + 0x9B05688C == targets[t * 8 + 5]
                                    and vg + 0x1F83D9AB == targets[t * 8 + 6]
                                    and vh + 0x5BE0CD19 == targets[t * 8 + 7]):
                                    var pw = List[UInt8]()
                                    for x in letters:
                                        pw.append(UInt8(x))
                                    found[t] = String(unsafe_from_utf8=pw)
    # Print in the task's hash order.
    for t in range(3):
        if found[t].byte_length() > 0:
            print(found[t] + " => " + hashes[t])
