// Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// CryptoKit does not exist on Linux, so SHA-256 is hand-written (one block per 5-letter message), as in main_c.c.
import Foundation

let hashes = [
    "1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad",
    "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b",
    "74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f",
]

let k: [UInt32] = [
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
]

@inline(__always) func ror(_ x: UInt32, _ n: UInt32) -> UInt32 { (x >> n) | (x << (32 - n)) }

// SHA-256 of a 5-byte message (the padded message is a single block); returns the 8 digest words.
func sha256of5(_ m: [UInt8], _ w: inout [UInt32]) -> [UInt32] {
    w[0] = UInt32(m[0]) << 24 | UInt32(m[1]) << 16 | UInt32(m[2]) << 8 | UInt32(m[3])
    w[1] = UInt32(m[4]) << 24 | 0x80 << 16
    for i in 2..<15 { w[i] = 0 }
    w[15] = 40  // message length in bits
    for i in 16..<64 {
        let s0 = ror(w[i - 15], 7) ^ ror(w[i - 15], 18) ^ (w[i - 15] >> 3)
        let s1 = ror(w[i - 2], 17) ^ ror(w[i - 2], 19) ^ (w[i - 2] >> 10)
        w[i] = w[i - 16] &+ s0 &+ w[i - 7] &+ s1
    }
    var a: UInt32 = 0x6a09e667, b: UInt32 = 0xbb67ae85, c: UInt32 = 0x3c6ef372, d: UInt32 = 0xa54ff53a
    var e: UInt32 = 0x510e527f, f: UInt32 = 0x9b05688c, g: UInt32 = 0x1f83d9ab, h: UInt32 = 0x5be0cd19
    for i in 0..<64 {
        let t1 = h &+ (ror(e, 6) ^ ror(e, 11) ^ ror(e, 25)) &+ ((e & f) ^ (~e & g)) &+ k[i] &+ w[i]
        let t2 = (ror(a, 2) ^ ror(a, 13) ^ ror(a, 22)) &+ ((a & b) ^ (a & c) ^ (b & c))
        h = g; g = f; f = e; e = d &+ t1; d = c; c = b; b = a; a = t1 &+ t2
    }
    return [a &+ 0x6a09e667, b &+ 0xbb67ae85, c &+ 0x3c6ef372, d &+ 0xa54ff53a,
            e &+ 0x510e527f, f &+ 0x9b05688c, g &+ 0x1f83d9ab, h &+ 0x5be0cd19]
}

let targets: [[UInt32]] = hashes.map { h in
    (0..<8).map { i in
        let s = h.index(h.startIndex, offsetBy: i * 8)
        return UInt32(h[s..<h.index(s, offsetBy: 8)], radix: 16)!
    }
}

// found[i] is the password for hash i; the lock keeps the shared array safe across threads.
var found = [String](repeating: "", count: hashes.count)
let lock = NSLock()

DispatchQueue.concurrentPerform(iterations: 26) { a in
    var letters: [UInt8] = [UInt8(a + 97), 0, 0, 0, 0]
    var w = [UInt32](repeating: 0, count: 64)
    for b: UInt8 in 97...122 {
        letters[1] = b
        for c: UInt8 in 97...122 {
            letters[2] = c
            for d: UInt8 in 97...122 {
                letters[3] = d
                for e: UInt8 in 97...122 {
                    letters[4] = e
                    let digest = sha256of5(letters, &w)
                    for t in 0..<targets.count where digest == targets[t] {
                        lock.lock()
                        found[t] = String(decoding: letters, as: UTF8.self)
                        lock.unlock()
                    }
                }
            }
        }
    }
}

// Print in the task's hash order, not in the order the threads finish.
for i in 0..<hashes.count where !found[i].isEmpty {
    print("\(found[i]) => \(hashes[i])")
}
