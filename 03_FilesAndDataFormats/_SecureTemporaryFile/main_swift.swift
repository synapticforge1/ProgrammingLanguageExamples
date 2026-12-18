// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

// mkstemp creates the file exclusively and returns it open
var template = Array((NSTemporaryDirectory() + "example_XXXXXX").utf8CString)
let fd = mkstemp(&template)
if fd < 0 {
    print("cannot create a temporary file")
    exit(1)
}
let path = String(cString: template)
let fm = FileManager.default
print("Temporary file created exclusively - Exists: \(fm.fileExists(atPath: path))")

let handle = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
handle.write("Hello, temporary file".data(using: .utf8)!)
try handle.seek(toOffset: 0)
let back = String(data: handle.readDataToEndOfFile(), encoding: .utf8)!
print("Wrote and read back: \(back)")
try handle.close()

try fm.removeItem(atPath: path)
print("Cleanup Check - Exists: \(fm.fileExists(atPath: path))")
