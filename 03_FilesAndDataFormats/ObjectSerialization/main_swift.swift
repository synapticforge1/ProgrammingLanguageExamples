// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_swift/objects.dat (D82); removal retries (Windows can briefly hold a deleted file). The classes write their own bytes (tag byte, 32-bit length, name): Codable has no binary class-hierarchy format in Linux Foundation.
import Foundation

class Entity {
    var name = "Entity"
    var tag: UInt8 { 0 }
    func printName() { print(name) }

    func bytes() -> [UInt8] {
        let nameBytes = Array(name.utf8)
        let n = UInt32(nameBytes.count)
        return [tag, UInt8(n & 255), UInt8((n >> 8) & 255), UInt8((n >> 16) & 255), UInt8((n >> 24) & 255)] + nameBytes
    }
}

class Person: Entity {  // Person inherits from Entity
    override init() {   // override constructor
        super.init()
        name = "Cletus"
    }
    override var tag: UInt8 { 1 }
}

// the tag byte decides the class
func readObjects(_ data: [UInt8]) -> [Entity] {
    var objects: [Entity] = []
    var pos = 0
    while pos < data.count {
        let e: Entity = data[pos] == 1 ? Person() : Entity()
        let n = Int(data[pos + 1]) | Int(data[pos + 2]) << 8 | Int(data[pos + 3]) << 16 | Int(data[pos + 4]) << 24
        e.name = String(decoding: data[(pos + 5)..<(pos + 5 + n)], as: UTF8.self)
        pos += 5 + n
        objects.append(e)
    }
    return objects
}

let fm = FileManager.default
let work = "work_swift"

// Windows can briefly hold a deleted file, so removal retries.
func removeWork() {
    for _ in 0..<50 {
        try? fm.removeItem(atPath: work)
        if !fm.fileExists(atPath: work) { return }
        Thread.sleep(forTimeInterval: 0.02)
    }
}

let instance1 = Person()
instance1.printName()

let instance2 = Entity()
instance2.printName()

removeWork()
try fm.createDirectory(atPath: work, withIntermediateDirectories: true)

// Serialize
let data = instance1.bytes() + instance2.bytes()
try Data(data).write(to: URL(fileURLWithPath: work + "/objects.dat"))
print("Serialized...")

// Unserialize
let loaded = readObjects([UInt8](try Data(contentsOf: URL(fileURLWithPath: work + "/objects.dat"))))
print("Unserialized...")

for e in loaded { e.printName() }
removeWork()
