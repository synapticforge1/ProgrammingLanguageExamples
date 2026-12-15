// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not. It runs inside WSL, with stdin and stdout passed through.
import Foundation

func query(_ data: inout [UInt8], _ length: inout Int) -> Bool {
    let message = Array("Here am I".utf8)
    if length < message.count { return false }
    for (i, b) in message.enumerated() { data[i] = b }
    length = message.count
    return true
}

if let line = readLine(), var size = Int(line.trimmingCharacters(in: .whitespacesAndNewlines)) {
    var data = [UInt8](repeating: 0, count: max(size, 16))
    if query(&data, &size) {
        print(String(decoding: data[0..<size], as: UTF8.self))
    }
}
