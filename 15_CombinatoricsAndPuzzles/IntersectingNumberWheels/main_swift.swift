// Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func nextFrom(_ w: inout [String: [String]], _ start: String) -> String {
    var name = start
    while true {
        let nxt = w[name]!.removeFirst()
        w[name]!.append(nxt)
        if let c = nxt.first, c >= "0" && c <= "9" {
            return nxt
        }
        name = nxt
    }
}

let groups = [
    "A: 1 2 3",
    "A: 1 B 2; B: 3 4",
    "A: 1 D D; D: 6 7 8",
    "A: 1 B C; B: 3 4; C: 5 B",
]
for group in groups {
    print("Intersecting Number Wheel group:\n  \(group)")
    var wheel: [String: [String]] = [:]
    var first: String? = nil
    for w in group.split(separator: ";") {
        let parts = w.split(separator: " ").map(String.init)
        let name = String(parts[0].dropLast())
        wheel[name] = Array(parts[1...])
        if first == nil { first = name }
    }
    var gen: [String] = []
    for _ in 0..<20 {
        gen.append(nextFrom(&wheel, first!))
    }
    print("  Generates:\n    \(gen.joined(separator: " ")) ...\n")
}
