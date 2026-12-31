// Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
// Transliterated from main_c.c (Rosetta Code has no Swift solution); SHA-256 is written by hand because Foundation on Linux has none. Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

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

func rotr(_ x: UInt32, _ n: UInt32) -> UInt32 { (x >> n) | (x << (32 - n)) }

func compress(_ h: inout [UInt32], _ p: [UInt8], _ offset: Int) {
    var w = [UInt32](repeating: 0, count: 64)
    for i in 0..<16 {
        let o = offset + 4 * i
        w[i] = UInt32(p[o]) << 24 | UInt32(p[o + 1]) << 16 | UInt32(p[o + 2]) << 8 | UInt32(p[o + 3])
    }
    for i in 16..<64 {
        let s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >> 3)
        let s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >> 10)
        w[i] = w[i - 16] &+ s0 &+ w[i - 7] &+ s1
    }
    var a = h[0], b = h[1], c = h[2], d = h[3], e = h[4], f = h[5], g = h[6], hh = h[7]
    for i in 0..<64 {
        let t1 = hh &+ (rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)) &+ ((e & f) ^ (~e & g)) &+ k[i] &+ w[i]
        let t2 = (rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)) &+ ((a & b) ^ (a & c) ^ (b & c))
        hh = g; g = f; f = e; e = d &+ t1; d = c; c = b; b = a; a = t1 &+ t2
    }
    h[0] = h[0] &+ a; h[1] = h[1] &+ b; h[2] = h[2] &+ c; h[3] = h[3] &+ d
    h[4] = h[4] &+ e; h[5] = h[5] &+ f; h[6] = h[6] &+ g; h[7] = h[7] &+ hh
}

// One-shot SHA-256 of a byte array.
func sha256(_ data: [UInt8]) -> [UInt8] {
    var h: [UInt32] = [0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19]
    var padded = data
    padded.append(0x80)
    while padded.count % 64 != 56 { padded.append(0) }
    let bits = UInt64(data.count) * 8
    for i in (0..<8).reversed() { padded.append(UInt8((bits >> UInt64(8 * i)) & 0xff)) }
    var offset = 0
    while offset < padded.count {
        compress(&h, padded, offset)
        offset += 64
    }
    var out = [UInt8]()
    for word in h {
        out.append(UInt8(word >> 24)); out.append(UInt8((word >> 16) & 0xff))
        out.append(UInt8((word >> 8) & 0xff)); out.append(UInt8(word & 0xff))
    }
    return out
}

func sha256MerkleTree(_ data: [UInt8], _ blockSize: Int) -> [UInt8]? {
    var digests = [[UInt8]]()
    var pos = 0
    while pos < data.count {
        let end = min(pos + blockSize, data.count)
        digests.append(sha256(Array(data[pos..<end])))
        pos = end
    }
    var length = digests.count
    if length == 0 { return nil }
    while length > 1 {
        var j = 0
        var i = 0
        while i < length {
            if i + 1 < length {
                digests[j] = sha256(digests[i] + digests[i + 1])
            } else {
                digests[j] = digests[i]
            }
            i += 2
            j += 1
        }
        length = j
    }
    return digests[0]
}

let filename = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "rsc/title.png"
guard let contents = FileManager.default.contents(atPath: filename) else {
    FileHandle.standardError.write("cannot read \(filename)\n".data(using: .utf8)!)
    exit(1)
}
if let digest = sha256MerkleTree([UInt8](contents), 1024) {
    print(digest.map { String(format: "%02x", $0) }.joined())
}
