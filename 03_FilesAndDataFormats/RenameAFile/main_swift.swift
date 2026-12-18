// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_swift/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Removal of the work folder is retried too (Windows can briefly hold a deleted file).
import Foundation

let fm = FileManager.default

// Remove the work folder, retrying while it is still there (the folder is on the Windows drive, which can briefly hold a deleted file).
func removeWork() {
    for _ in 0..<50 {
        try? fm.removeItem(atPath: "work_swift")
        if !fm.fileExists(atPath: "work_swift") { return }
        Thread.sleep(forTimeInterval: 0.02)
    }
    fatalError("cannot remove work_swift")
}

removeWork()
try fm.createDirectory(atPath: "work_swift/docs", withIntermediateDirectories: true)
try fm.copyItem(atPath: "docs/input.txt", toPath: "work_swift/docs/input.txt")

try fm.moveItem(atPath: "work_swift/docs/input.txt", toPath: "work_swift/docs/output.txt")
print("Renamed docs/input.txt to docs/output.txt")
try fm.moveItem(atPath: "work_swift/docs", toPath: "work_swift/mydocs")
print("Renamed docs to mydocs")
print("mydocs/output.txt exists: \(fm.fileExists(atPath: "work_swift/mydocs/output.txt"))")
removeWork()
print("Filesystem root: skipped (needs administrator rights)")
