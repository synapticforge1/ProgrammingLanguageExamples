// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_py.py.
import Foundation
func runner() -> String {
    // A reserved String avoids repeated reallocation.
    var output = ""
    output.reserveCapacity(8_000_000)
    for i in 1...1_000_000 {
        output += String(i)
        output += " "
    }
    return output
}

let clock = ContinuousClock()
var output = ""
let elapsed = clock.measure { output = runner() }

// The string itself is not printed (about 6.9 MB); a summary read back from it is.
let count = output.utf8.reduce(0) { $1 == 32 ? $0 + 1 : $0 }
let last = output.split(separator: " ").last!
print("Built a string of \(count) numbers: \(output.utf8.count) characters")
print("Last number: \(last)")

let c = elapsed.components
let ms = Double(c.seconds) * 1000 + Double(c.attoseconds) / 1e15
FileHandle.standardError.write(Data("\(ms) milli-s\n".utf8))
