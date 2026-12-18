// Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in a fresh work_swift/ folder (D82): copies rsc/config.txt there, updates that file in place, prints it back and removes work_swift/ (retries removal: Windows can briefly hold a deleted file).
// The option regex is matched by hand.
import Foundation

struct Entry {
    var text: String // the line, or the option name
    var value: String? = nil
    var isOption = false
    var disabled = false
    func render() -> String {
        isOption ? (disabled ? "; " : "") + text + (value.map { " " + $0 } ?? "") : text
    }
}

var contents: [Entry] = []

func isSpace(_ c: UInt8) -> Bool { c == 32 || (c >= 9 && c <= 13) }
func isWord(_ c: UInt8) -> Bool { (c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122) || c == 95 }

// the Python regex ^\s*(;*)\s*(\w+)(?:\s+(.+?))?\s*$
func matchOption(_ s: [UInt8]) -> (disabled: Bool, name: String, value: String?)? {
    let n = s.count
    var i = 0
    while i < n && isSpace(s[i]) { i += 1 }
    var j = i
    while j < n && s[j] == 59 { j += 1 }
    let disabled = j > i
    i = j
    while i < n && isSpace(s[i]) { i += 1 }
    var k = i
    while k < n && isWord(s[k]) { k += 1 }
    if k == i { return nil }
    let name = String(decoding: s[i..<k], as: UTF8.self)
    if k == n { return (disabled, name, nil) }
    if !isSpace(s[k]) { return nil }
    var m = k
    while m < n && isSpace(s[m]) { m += 1 }
    var e = n
    while e > m && isSpace(s[e - 1]) { e -= 1 }
    if m == e { return (disabled, name, nil) }
    return (disabled, name, String(decoding: s[m..<e], as: UTF8.self))
}

func optionIndex(_ name: String) -> Int? { contents.firstIndex { $0.isOption && $0.text == name } }

func setOption(_ name: String, _ value: String?, _ disabled: Bool) {
    let name = name.uppercased()
    if let i = optionIndex(name) {
        contents[i].value = value
        contents[i].disabled = disabled
    } else {
        contents.append(Entry(text: name, value: value, isOption: true, disabled: disabled))
    }
}

func parseLine(_ line: String) {
    var b = Array(line.utf8)
    while let f = b.first, isSpace(f) { b.removeFirst() }
    while let l = b.last, isSpace(l) { b.removeLast() }
    // keep printable ASCII (and white space) only, like Python's string.printable
    let s = b.filter { ($0 >= 32 && $0 < 127) || ($0 >= 9 && $0 <= 13) }
    if let m = matchOption(s) {
        let name = m.name.uppercased()
        if optionIndex(name) == nil { setOption(name, m.value, m.disabled) }
    } else if s.first != 59 {
        var r = Array(line.utf8)
        while let l = r.last, isSpace(l) { r.removeLast() }
        contents.append(Entry(text: String(decoding: r, as: UTF8.self)))
    }
}

// Remove the work folder, retrying (Windows can briefly hold a deleted file).
func removeWork() {
    let fm = FileManager.default
    for _ in 0..<50 {
        try? fm.removeItem(atPath: "work_swift")
        if !fm.fileExists(atPath: "work_swift") { return }
        usleep(20000)
    }
    try! fm.removeItem(atPath: "work_swift")
}

removeWork()
try! FileManager.default.createDirectory(atPath: "work_swift", withIntermediateDirectories: true)
try! FileManager.default.copyItem(atPath: "rsc/config.txt", toPath: "work_swift/config.txt")
let text = try! String(contentsOfFile: "work_swift/config.txt", encoding: .utf8)
var lines = text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
if lines.last == "" { lines.removeLast() }
for line in lines { parseLine(line) }
setOption("needspeeling", nil, true)
setOption("seedsremoved", nil, false)
setOption("numberofbananas", "1024", false)
setOption("numberofstrawberries", "62000", false)
try! (contents.map { $0.render() }.joined(separator: "\n") + "\n").write(toFile: "work_swift/config.txt", atomically: false, encoding: .utf8)
print(try! String(contentsOfFile: "work_swift/config.txt", encoding: .utf8), terminator: "")
removeWork()
