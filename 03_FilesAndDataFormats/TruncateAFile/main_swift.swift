// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let fm = FileManager.default

func fileSize(_ path: String) -> Int {
    let attrs = try! fm.attributesOfItem(atPath: path)
    return (attrs[.size] as! NSNumber).intValue
}

func truncateFile(_ name: String, _ newSize: Int) {
    var isDir: ObjCBool = false
    if !fm.fileExists(atPath: name, isDirectory: &isDir) || isDir.boolValue {
        print("File not found")
        return
    }
    if newSize >= fileSize(name) {
        print("Requested file size isn't less than existing size")
        return
    }
    do {
        let handle = try FileHandle(forWritingTo: URL(fileURLWithPath: name))
        try handle.truncate(atOffset: UInt64(newSize))
        try handle.close()
        print("Truncated test.txt to \(newSize) bytes")
    } catch {
        print(error)
    }
}

// retries removal (Windows can briefly hold a deleted file)
func removeWork() {
    for _ in 0..<50 {
        try? fm.removeItem(atPath: "work_swift")
        if !fm.fileExists(atPath: "work_swift") { return }
        Thread.sleep(forTimeInterval: 0.02)
    }
    try! fm.removeItem(atPath: "work_swift")
}

removeWork()
try fm.createDirectory(atPath: "work_swift", withIntermediateDirectories: true)
let path = "work_swift/test.txt"
try fm.copyItem(atPath: "rsc/test.txt", toPath: path)
print("before: test.txt has \(fileSize(path)) bytes")
truncateFile(path, 10)
print("after: test.txt has \(fileSize(path)) bytes: \(try String(contentsOfFile: path, encoding: .utf8))")
truncateFile(path, 10)
truncateFile("work_swift/missing.txt", 5)
removeWork()
