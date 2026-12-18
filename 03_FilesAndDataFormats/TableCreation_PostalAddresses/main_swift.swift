// Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_swift/ (D82); removal retries (Windows can briefly hold a deleted file).
import Foundation

let recordLength = 127  // 8 bytes id, 2 bytes text length, 117 bytes text
let work = "work_swift"
let file = work + "/addresses.dat"
let fm = FileManager.default

// Windows can briefly hold a deleted file, so removal retries.
func removeWork() {
    for _ in 0..<50 {
        try? fm.removeItem(atPath: work)
        if !fm.fileExists(atPath: work) { return }
        Thread.sleep(forTimeInterval: 0.02)
    }
    fatalError("cannot remove \(work)")
}

func toFixedLength(_ s: String, _ n: Int) -> String {
    return String((s + String(repeating: " ", count: n)).prefix(n))
}

func trimEnd(_ s: String) -> String {
    var t = Substring(s)
    while t.last == " " { t.removeLast() }
    return String(t)
}

struct Address {
    var id: UInt64
    var name: String
    var street: String
    var city: String
    var state: String
    var zipCode: String

    func writeRecord() throws {
        let text = toFixedLength(name, 30) + toFixedLength(street, 50) + toFixedLength(city, 25)
            + state + toFixedLength(zipCode, 10)
        var rec = [UInt8]()
        for i in 0..<8 { rec.append(UInt8((id >> UInt64(56 - 8 * i)) & 0xff)) }
        rec.append(UInt8(text.utf8.count >> 8))
        rec.append(UInt8(text.utf8.count & 0xff))
        rec.append(contentsOf: Array(text.utf8))
        let h = try FileHandle(forUpdating: URL(fileURLWithPath: file))
        try h.seek(toOffset: UInt64((Int(id) - 1) * recordLength))
        try h.write(contentsOf: Data(rec))
        try h.close()
    }

    static func readRecord(_ id: UInt64) throws -> Address {
        let h = try FileHandle(forReadingFrom: URL(fileURLWithPath: file))
        try h.seek(toOffset: UInt64((Int(id) - 1) * recordLength))
        let rec = [UInt8](try h.read(upToCount: recordLength) ?? Data())
        try h.close()
        var id2: UInt64 = 0
        for i in 0..<8 { id2 = (id2 << 8) | UInt64(rec[i]) }
        if id != id2 {
            print("Database is corrupt")
            exit(1)
        }
        let n = Int(rec[8]) << 8 | Int(rec[9])
        let text = Array(String(decoding: rec[10..<(10 + n)], as: UTF8.self))
        func cut(_ a: Int, _ b: Int) -> String { return String(text[a..<b]) }
        return Address(id: id, name: trimEnd(cut(0, 30)), street: trimEnd(cut(30, 80)), city: trimEnd(cut(80, 105)),
                       state: cut(105, 107), zipCode: trimEnd(cut(107, text.count)))
    }

    func show() {
        print("Id       : \(id)")
        print("Name     : \(name)")
        print("Street   : \(street)")
        print("City     : \(city)")
        print("State    : \(state)")
        print("Zip Code : \(zipCode)")
        print("")
    }
}

removeWork()
try fm.createDirectory(atPath: work, withIntermediateDirectories: true)
fm.createFile(atPath: file, contents: nil)
let addresses = [
    Address(id: 1, name: "FSF Inc.", street: "51 Franklin Street", city: "Boston", state: "MA", zipCode: "02110-1301"),
    Address(id: 2, name: "The White House", street: "The Oval Office, 1600 Pennsylvania Avenue NW", city: "Washington", state: "DC", zipCode: "20500"),
]
// write the address records to the file
for a in addresses { try a.writeRecord() }

// now read them back in reverse order and print them out
for i in stride(from: 2, through: 1, by: -1) {
    try Address.readRecord(UInt64(i)).show()
}
removeWork()
