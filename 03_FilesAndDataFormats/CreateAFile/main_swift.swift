// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_swift/ and skips the filesystem root (D82); removal retries (Windows can briefly hold a deleted file).
import Foundation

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

removeWork()
try fm.createDirectory(atPath: work, withIntermediateDirectories: true)

let filePaths = ["output.txt"]
let dirPaths = ["docs"]

for path in dirPaths {
    do {
        try fm.createDirectory(atPath: work + "/" + path, withIntermediateDirectories: false)
        print("\(path) successfully created")
    } catch {
        print("\(path) already exists")
    }
}

for path in filePaths {
    if fm.createFile(atPath: work + "/" + path, contents: nil) {
        print("\(path) successfully created")
    } else {
        print("\(path) already exists")
    }
}

print("Filesystem root skipped (D82): creating files there needs administrator rights")
removeWork()
