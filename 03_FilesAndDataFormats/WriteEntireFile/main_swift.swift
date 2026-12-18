// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_swift/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
import Foundation

let fm = FileManager.default

// Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
func removeWork() {
    for _ in 0..<50 {
        try? fm.removeItem(atPath: "work_swift")
        if !fm.fileExists(atPath: "work_swift") { return }
        Thread.sleep(forTimeInterval: 0.02)
    }
    fatalError("cannot remove work_swift")
}

removeWork()
try fm.createDirectory(atPath: "work_swift", withIntermediateDirectories: true)
let path = "work_swift/filename.txt"

func size(_ p: String) -> Int {
    let attrs = try? fm.attributesOfItem(atPath: p)
    return (attrs?[.size] as? NSNumber)?.intValue ?? -1
}

try "Old content, longer than the new text.".write(toFile: path, atomically: false, encoding: .utf8)
print("wrote filename.txt (\(size(path)) bytes)")

try "Sample text.".write(toFile: path, atomically: false, encoding: .utf8)
print("overwrote filename.txt (\(size(path)) bytes)")

print("read back: " + (try String(contentsOfFile: path, encoding: .utf8)))
removeWork()
