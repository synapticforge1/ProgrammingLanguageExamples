// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in a fresh work_swift/ folder (D82): copies rsc/input_original.txt there, removes 3 lines from line 2, prints before and after, cleans up. Retries removal (Windows can briefly hold a deleted file).
import Foundation

let fm = FileManager.default

func removeLines(_ fileName: String, _ startLine: Int, _ numLines: Int) throws {
    precondition(!fileName.isEmpty && startLine >= 1 && numLines >= 1, "Invalid input parameters")
    let name = (fileName as NSString).lastPathComponent
    guard fm.fileExists(atPath: fileName) else {
        print("\(name) does not exist")
        return
    }
    let text = try String(contentsOfFile: fileName, encoding: .utf8)
    var lines = text.components(separatedBy: "\n")
    // a final newline leaves an empty last piece: it is not a line
    let endsWithNewline = text.hasSuffix("\n")
    if endsWithNewline { lines.removeLast() }
    let size = lines.count
    if startLine > size {
        print("The starting line is beyond the length of the file")
        return
    }
    var n = numLines
    if startLine + numLines - 1 > size {
        print("Attempting to remove some lines which are beyond the end of the file")
        n = size - startLine + 1
    }
    let kept = Array(lines[0..<(startLine - 1)]) + Array(lines[(startLine + n - 1)...])
    try (kept.joined(separator: "\n") + (endsWithNewline ? "\n" : "")).write(toFile: fileName, atomically: false, encoding: .utf8)
}

func printFile(_ fileName: String, _ message: String) throws {
    let name = (fileName as NSString).lastPathComponent
    guard fm.fileExists(atPath: fileName) else {
        print("\(name) does not exist")
        return
    }
    print("\nContents of \(name) \(message):")
    var lines = try String(contentsOfFile: fileName, encoding: .utf8).components(separatedBy: "\n")
    if lines.last == "" { lines.removeLast() }
    for line in lines {
        print(line.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}

// Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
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
try fm.copyItem(atPath: "rsc/input_original.txt", toPath: "work_swift/input.txt")

try printFile("work_swift/input.txt", "before removal")
try removeLines("work_swift/input.txt", 2, 3)
try printFile("work_swift/input.txt", "after removal of 3 lines starting from the second")
removeWork()
