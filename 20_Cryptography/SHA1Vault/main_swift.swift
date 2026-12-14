// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_c.c. Swift on Linux has no SHA-1 in Foundation, so it is written by hand (one block per message).
import Foundation

func rol(_ x: UInt32, _ n: UInt32) -> UInt32 { return (x << n) | (x >> (32 - n)) }

// SHA-1 of a message shorter than 56 bytes (a single 64-byte block).
func sha1(_ msg: [UInt8]) -> [UInt8] {
    var block = [UInt8](repeating: 0, count: 64)
    for i in 0..<msg.count { block[i] = msg[i] }
    block[msg.count] = 0x80
    let bits = UInt64(msg.count) * 8
    for i in 0..<8 { block[63 - i] = UInt8(truncatingIfNeeded: bits >> UInt64(8 * i)) }
    var w = [UInt32](repeating: 0, count: 80)
    for i in 0..<16 {
        w[i] = (UInt32(block[4 * i]) << 24) | (UInt32(block[4 * i + 1]) << 16) | (UInt32(block[4 * i + 2]) << 8) | UInt32(block[4 * i + 3])
    }
    for i in 16..<80 { w[i] = rol(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1) }
    var h: [UInt32] = [0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476, 0xC3D2E1F0]
    var a = h[0], b = h[1], c = h[2], d = h[3], e = h[4]
    for i in 0..<80 {
        var f: UInt32
        var k: UInt32
        if i < 20 { f = (b & c) | (~b & d); k = 0x5A827999 }
        else if i < 40 { f = b ^ c ^ d; k = 0x6ED9EBA1 }
        else if i < 60 { f = (b & c) | (b & d) | (c & d); k = 0x8F1BBCDC }
        else { f = b ^ c ^ d; k = 0xCA62C1D6 }
        let t = rol(a, 5) &+ f &+ e &+ k &+ w[i]
        e = d; d = c; c = rol(b, 30); b = a; a = t
    }
    h[0] = h[0] &+ a; h[1] = h[1] &+ b; h[2] = h[2] &+ c; h[3] = h[3] &+ d; h[4] = h[4] &+ e
    return (0..<20).map { UInt8(truncatingIfNeeded: h[$0 / 4] >> UInt32(24 - 8 * ($0 % 4))) }
}

// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
func sha1Xor(_ data: [UInt8], _ key: String) -> [UInt8] {
    let mask = sha1(Array(key.utf8))
    return data.enumerated().map { $0.element ^ mask[$0.offset % mask.count] }
}

let text = "Default Secret Message"
let key = "standard-key"
let enc = sha1Xor(Array(text.utf8), key)
let dec = sha1Xor(enc, key)
print("Message:   \(text)")
print("Encrypted: " + enc.map { String(format: "%02x", $0) }.joined())
print("Decrypted: " + String(decoding: dec, as: UTF8.self))
