// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Transliterated from main_ts.ts (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let pad = "rsc/pad.1tp" // the task's Wikipedia example pad (never changed)
let copy = "otp_demo.1tp" // temporary working copy, deleted at the end
let message = "SEND MORE MONEY TO THE OLD MILL AT NOON"

// Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
func letters(_ s: String) -> [UInt8] {
    return Array(s.uppercased().utf8).filter { $0 >= 65 && $0 <= 90 }
}

// Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
func shift(_ text: [UInt8], _ key: [UInt8], _ sign: Int) -> [UInt8] {
    var out: [UInt8] = []
    for i in 0..<text.count {
        let v = (Int(text[i]) - 65 + sign * (Int(key[i]) - 65) + 26) % 26
        out.append(UInt8(v + 65))
    }
    return out
}

func str(_ b: [UInt8]) -> String { return String(decoding: b, as: UTF8.self) }

func readLines(_ path: String) -> [String] {
    let text = try! String(contentsOfFile: path, encoding: .utf8)
    var lines = text.components(separatedBy: "\n")
    lines.removeLast() // text after the final newline
    return lines
}

func writeLines(_ path: String, _ lines: [String]) {
    try! (lines.joined(separator: "\n") + "\n").write(toFile: path, atomically: false, encoding: .utf8)
}

// Use the next unused pad line: return its index and mark it used with '-'.
func useKey(_ lines: inout [String]) -> Int {
    for i in 0..<lines.count where lines[i].hasPrefix(" ") {
        lines[i] = "-" + String(lines[i].dropFirst())
        return i
    }
    fatalError("pad is all used up")
}

func rtrim(_ s: String) -> String {
    var t = s
    while t.hasSuffix(" ") { t.removeLast() }
    return t
}

try? FileManager.default.removeItem(atPath: copy)
try! FileManager.default.copyItem(atPath: pad, toPath: copy)
var lines = readLines(copy)
let used = lines.filter { $0.hasPrefix("-") }.count
print("Pad copy \(copy): \(lines.count) lines, \(used) used")

let plain = letters(message)
print("Message    : \(message)")
print("Plaintext  : \(str(plain))")

let idx = useKey(&lines)
var key = Array(letters(lines[idx]).prefix(plain.count))
print("Pad line   : \(idx + 1)")
print("Key letters: \(str(key))")
let cipher = shift(plain, key, 1)
print("Ciphertext : \(str(cipher))")
writeLines(copy, lines)

print("Pad copy after encryption:")
for line in readLines(copy) { print(rtrim(line)) }

// The receiver's side: the same pad line, now marked used, decrypts the message.
lines = readLines(copy)
key = Array(letters(lines[idx]).prefix(cipher.count))
print("Decrypted  : \(str(shift(cipher, key, -1)))")

try! FileManager.default.removeItem(atPath: copy)
print("Pad copy deleted.")
