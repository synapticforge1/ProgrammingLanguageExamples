// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func getCode(_ c: Character) -> String {
    switch c {
    case "B", "F", "P", "V": return "1"
    case "C", "G", "J", "K", "Q", "S", "X", "Z": return "2"
    case "D", "T": return "3"
    case "L": return "4"
    case "M", "N": return "5"
    case "R": return "6"
    case "H", "W": return "-"
    default: return ""
    }
}

func soundex(_ s: String) -> String {
    let chars = Array(s.uppercased())
    if chars.isEmpty { return "" }
    var result = String(chars[0])
    var prev = getCode(chars[0])
    var count = 1
    for ch in chars.dropFirst() {
        if count == 4 { break }
        let curr = getCode(ch)
        if curr != "" && curr != "-" && curr != prev {
            result += curr
            count += 1
        }
        if curr != "-" { prev = curr }
    }
    while result.count < 4 { result += "0" }
    return String(result.prefix(4))
}

let pairs = [
    ("Ashcraft", "A261"), ("Ashcroft", "A261"), ("Gauss", "G200"), ("Ghosh", "G200"),
    ("Hilbert", "H416"), ("Heilbronn", "H416"), ("Lee", "L000"), ("Lloyd", "L300"),
    ("Moses", "M220"), ("Pfister", "P236"), ("Robert", "R163"), ("Rupert", "R163"),
    ("Rubin", "R150"), ("Tymczak", "T522"), ("Soundex", "S532"), ("Example", "E251"),
]
for (name, code) in pairs {
    let padded = name + String(repeating: " ", count: max(0, 9 - name.count))
    print("\(padded) -> \(code) -> \(soundex(name) == code)")
}
