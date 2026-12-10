// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Transliterated from main_c.c (Rosetta Code has no Swift solution; Foundation on Linux has no MD5). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

func rol(_ v: UInt32, _ amt: UInt32) -> UInt32 {
    return (v << amt) | (v >> (32 - amt))
}

func mixFunction(_ round: Int, _ b: UInt32, _ c: UInt32, _ d: UInt32) -> UInt32 {
    switch round {
    case 0: return (b & c) | (~b & d)
    case 1: return (d & b) | (~d & c)
    case 2: return b ^ c ^ d
    default: return c ^ (b | ~d)
    }
}

func md5(_ msg: [UInt8]) -> [UInt8] {
    let M = [1, 5, 3, 7]
    let O = [0, 1, 5, 0]
    let rots: [[UInt32]] = [[7, 12, 17, 22], [5, 9, 14, 20], [4, 11, 16, 23], [6, 10, 15, 21]]
    let k: [UInt32] = (0..<64).map { UInt32(abs(sin(Double($0 + 1))) * 4294967296.0) }
    var h: [UInt32] = [0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476]

    let mlen = msg.count
    let grps = 1 + (mlen + 8) / 64
    var msg2 = [UInt8](repeating: 0, count: 64 * grps)
    for i in 0..<mlen { msg2[i] = msg[i] }
    msg2[mlen] = 0x80
    let bits = UInt64(8 * mlen)
    for i in 0..<8 { msg2[64 * grps - 8 + i] = UInt8((bits >> UInt64(8 * i)) & 0xff) }

    for grp in 0..<grps {
        var w = [UInt32](repeating: 0, count: 16)
        for i in 0..<16 {
            let b = grp * 64 + 4 * i
            w[i] = UInt32(msg2[b]) | (UInt32(msg2[b + 1]) << 8) | (UInt32(msg2[b + 2]) << 16) | (UInt32(msg2[b + 3]) << 24)
        }
        var a = h[0], b = h[1], c = h[2], d = h[3]
        for p in 0..<4 {
            for q in 0..<16 {
                let g = (M[p] * q + O[p]) % 16
                let f = b &+ rol(a &+ mixFunction(p, b, c, d) &+ k[q + 16 * p] &+ w[g], rots[p][q % 4])
                a = d
                d = c
                c = b
                b = f
            }
        }
        h[0] = h[0] &+ a
        h[1] = h[1] &+ b
        h[2] = h[2] &+ c
        h[3] = h[3] &+ d
    }

    var out = [UInt8]()
    for word in h {
        for i in 0..<4 { out.append(UInt8((word >> UInt32(8 * i)) & 0xff)) }
    }
    return out
}

let input = "Hello, World!"
let digest = md5(Array(input.utf8))
let hex = digest.map { String(format: "%02x", $0) }.joined()
print("Original Text: \(input)")
print("MD5 Hash:      \(hex)")
