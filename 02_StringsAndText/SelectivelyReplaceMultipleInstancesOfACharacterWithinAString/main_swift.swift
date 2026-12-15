// Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func trString(_ oldString: String, _ repDict: [Character: [Int: Character]]) -> String {
    var seen: [Character: Int] = [:]
    var newChars = ""
    for c in oldString {
        let i = (seen[c] ?? 0) + 1
        seen[c] = i
        newChars.append(repDict[c]?[i] ?? c)
    }
    return newChars
}

let rep: [Character: [Int: Character]] = [
    "a": [1: "A", 2: "B", 4: "C", 5: "D"],
    "b": [1: "E"],
    "r": [2: "F"],
]
print("abracadabra -> " + trString("abracadabra", rep))
