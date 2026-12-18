// Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let text = try String(contentsOfFile: "rsc/rosetta.conf", encoding: .utf8)

// Parallel arrays keep insertion order, like the Python dict.
var keys: [String] = ["Needs Peeling"]
var values: [String] = ["true"]

func put(_ key: String, _ value: String) {
    if let i = keys.firstIndex(of: key) {
        values[i] = value
    } else {
        keys.append(key)
        values.append(value)
    }
}

for raw in text.split(separator: "\n", omittingEmptySubsequences: false) {
    let line = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if line.isEmpty || line.hasPrefix("#") || line.hasPrefix(";") { continue }

    var key = line
    var value = ""
    if let space = line.firstIndex(of: " ") {
        key = String(line[line.startIndex..<space])
        value = String(line[line.index(after: space)...])
    }
    switch key {
    case "FULLNAME": put("Full Name", value)
    case "FAVOURITEFRUIT": put("Favorite Fruit", value)
    case "NEEDSPEELING": put("Needs Peeling", value)
    case "SEEDSREMOVED": put("Seeds Removed", value)
    case "OTHERFAMILY":
        let items = value.split(separator: ",", omittingEmptySubsequences: false).map {
            "'" + ($0.trimmingCharacters(in: .whitespaces)) + "'"
        }
        put("Other Family", "[" + items.joined(separator: ", ") + "]")
    default: print("Encountered unexpected key \(key)=\(value)")
    }
}

for (i, key) in keys.enumerated() {
    print("\(key):")
    print(values[i])
    print("")
}
