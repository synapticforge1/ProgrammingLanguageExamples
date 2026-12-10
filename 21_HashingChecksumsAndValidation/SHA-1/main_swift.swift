// Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
// Transliterated from main_java.java (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func rotl(_ x: UInt32, _ n: UInt32) -> UInt32 { (x << n) | (x >> (32 - n)) }

func messageDigest(_ message: String) -> String {
    var state: [UInt32] = [0x67452301, 0xefcdab89, 0x98badcfe, 0x10325476, 0xc3d2e1f0]
    let msg = Array(message.utf8)
    let total = ((msg.count + 9 + 63) / 64) * 64
    var bytes = [UInt8](repeating: 0, count: total)
    for i in 0..<msg.count { bytes[i] = msg[i] }
    bytes[msg.count] = 0x80
    let bitLength = UInt64(msg.count) * 8
    for i in 0..<8 { bytes[total - 1 - i] = UInt8(truncatingIfNeeded: bitLength >> UInt64(8 * i)) }
    for blk in 0..<(total / 64) {
        var w = [UInt32](repeating: 0, count: 80)
        for j in 0..<64 {
            w[j / 4] |= UInt32(bytes[blk * 64 + j]) << UInt32((3 - j % 4) * 8)
        }
        for j in 16..<80 { w[j] = rotl(w[j-3] ^ w[j-8] ^ w[j-14] ^ w[j-16], 1) }
        var a = state[0], b = state[1], c = state[2], d = state[3], e = state[4]
        for j in 0..<80 {
            var f: UInt32 = 0, k: UInt32 = 0
            switch j / 20 {
            case 0: f = (b & c) | (~b & d);            k = 0x5a827999
            case 1: f = b ^ c ^ d;                     k = 0x6ed9eba1
            case 2: f = (b & c) | (b & d) | (c & d);   k = 0x8f1bbcdc
            default: f = b ^ c ^ d;                    k = 0xca62c1d6
            }
            let temp = rotl(a, 5) &+ f &+ e &+ k &+ w[j]
            e = d; d = c; c = rotl(b, 30); b = a; a = temp
        }
        state[0] = state[0] &+ a; state[1] = state[1] &+ b; state[2] = state[2] &+ c
        state[3] = state[3] &+ d; state[4] = state[4] &+ e
    }
    var out = ""
    for s in state {
        let h = String(s, radix: 16)
        out += String(repeating: "0", count: 8 - h.count) + h
    }
    return out
}

print(messageDigest("Ars longa, vita brevis"))
