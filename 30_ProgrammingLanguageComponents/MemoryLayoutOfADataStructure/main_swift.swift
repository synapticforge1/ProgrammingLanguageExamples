// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One bit per pin in a UInt16 OptionSet, like the Go version; the second struct shows nine Bool fields.
struct Rs232P9: OptionSet {
    let rawValue: UInt16
    static let cd  = Rs232P9(rawValue: 1 << 0)
    static let rd  = Rs232P9(rawValue: 1 << 1)
    static let td  = Rs232P9(rawValue: 1 << 2)
    static let dtr = Rs232P9(rawValue: 1 << 3)
    static let sg  = Rs232P9(rawValue: 1 << 4)
    static let dsr = Rs232P9(rawValue: 1 << 5)
    static let rts = Rs232P9(rawValue: 1 << 6)
    static let cts = Rs232P9(rawValue: 1 << 7)
    static let ri  = Rs232P9(rawValue: 1 << 8)
}

struct Rs232Bools {
    var cd = false, rd = false, td = false, dtr = false, sg = false, dsr = false, rts = false, cts = false, ri = false
}

let p: Rs232P9 = [.ri, .td, .cd]
var hex = String(p.rawValue, radix: 16)
while hex.count < 4 { hex = "0" + hex }
print("RS-232 9-pin plug as a Swift OptionSet over UInt16")
print("size: \(MemoryLayout<Rs232P9>.size) bytes")
print("size as nine Bool fields: \(MemoryLayout<Rs232Bools>.size) bytes")
print("word: 0x\(hex)")
let pins: [(String, Rs232P9)] = [("CD", .cd), ("RD", .rd), ("TD", .td), ("DTR", .dtr), ("SG", .sg),
                                 ("DSR", .dsr), ("RTS", .rts), ("CTS", .cts), ("RI", .ri)]
print(pins.map { "\($0.0)=\(p.contains($0.1) ? 1 : 0)" }.joined(separator: " "))
