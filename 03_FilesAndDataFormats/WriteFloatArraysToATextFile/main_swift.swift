// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_swift/ (D82); removal retries (Windows can briefly hold a deleted file).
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

let x: [Double] = [1, 2, 3, 1e11]
var text = ""
for v in x {
    text += String(format: "%.3g\t%.5g\n", v, v.squareRoot())
}
try text.write(toFile: work + "/sqrt.dat", atomically: false, encoding: .utf8)

// check: read the file back and print it
print(try String(contentsOfFile: work + "/sqrt.dat", encoding: .utf8), terminator: "")
removeWork()
