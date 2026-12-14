// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func toSeq(_ x: UInt64) -> [UInt8] {
    var i = 9
    while i > 0 {
        if x & (UInt64(127) << UInt64(i * 7)) != 0 { break }
        i -= 1
    }
    var out: [UInt8] = []
    for j in 0...i {
        out.append(UInt8((x >> UInt64((i - j) * 7)) & 127) | 128)
    }
    out[i] ^= 128
    return out
}

func fromSeq(_ seq: [UInt8]) -> UInt64 {
    var r: UInt64 = 0
    for b in seq {
        r = (r << 7) | UInt64(b & 127)
        if b & 128 == 0 { break }
    }
    return r
}

// Printing for the shared output: octets as groups of eight bits joined by '_'.
func octetBits(_ b: UInt8) -> String {
    let s = String(b, radix: 2)
    return String(repeating: "0", count: 8 - s.count) + s
}

func padLeft(_ s: String, _ width: Int) -> String {
    return String(repeating: " ", count: max(0, width - s.count)) + s
}

func binString(_ x: UInt64) -> String {
    var n = 1
    while n < 8 && (x >> UInt64(8 * n)) != 0 { n += 1 }
    var parts: [String] = []
    for i in stride(from: n - 1, through: 0, by: -1) {
        parts.append(octetBits(UInt8((x >> UInt64(8 * i)) & 255)))
    }
    return parts.joined(separator: "_")
}

// Most significant group first, continuation flag set on all but the first octet.
func vlqString(_ seq: [UInt8]) -> String {
    var parts: [String] = []
    for (i, b) in seq.enumerated() {
        parts.append(octetBits((b & 127) | (i > 0 ? 128 : 0)))
    }
    return parts.joined(separator: "_")
}

let xs: [UInt64] = [254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff]
for x in xs {
    let s = toSeq(x)
    print("int: \(padLeft(String(x), 7)) bin: \(padLeft(binString(x), 26)) vlq: \(padLeft(vlqString(s), 35)) vlq->int: \(padLeft(String(fromSeq(s)), 7))")
}
