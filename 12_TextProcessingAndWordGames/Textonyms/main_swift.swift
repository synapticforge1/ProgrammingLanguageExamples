// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import Foundation

func textCharacter(_ ch: Character) -> Character? {
    switch (ch) {
    case "a", "b", "c":
        return "2"
    case "d", "e", "f":
        return "3"
    case "g", "h", "i":
        return "4"
    case "j", "k", "l":
        return "5"
    case "m", "n", "o":
        return "6"
    case "p", "q", "r", "s":
        return "7"
    case "t", "u", "v":
        return "8"
    case "w", "x", "y", "z":
        return "9"
    default:
        return nil
    }
}

func textString(_ string: String) -> String? {
    var result = String()
    result.reserveCapacity(string.count)
    for ch in string {
        if let tch = textCharacter(ch) {
            result.append(tch)
        } else {
            return nil
        }
    }
    return result
}

func findTextonyms(_ path: String) throws {
    var dict = Dictionary<String, [String]>()
    let contents = try String(contentsOfFile: path, encoding: String.Encoding.ascii)
    var count = 0
    var total = 0
    for line in contents.components(separatedBy: .whitespacesAndNewlines) {
        if line.isEmpty {
            continue
        }
        total += 1
        let word = line.lowercased()
        if let text = textString(word) {
            dict[text, default: []].append(word)
            count += 1
        }
    }
    let textonyms = dict.filter{$0.1.count > 1}
    print("Read \(total) words from '\(path)'")
    print("\nThere are \(count) words in \(path) which can be represented by the Textonyms mapping.")
    print("They require \(dict.count) digit combinations to represent them.")
    print("\(textonyms.count) digit combinations represent Textonyms.")
    let most = dict.values.map { $0.count }.max() ?? 0
    print("\nThe numbers mapping to the most words map to \(most) words each:")
    for key in dict.filter({ $0.1.count == most }).keys.sorted() {
        print("  \(key) maps to: \(dict[key]!.joined(separator: ", "))")
    }

    // Interactive conversions: fixed moves instead of stdin, so the output is deterministic
    for move in ["269", "paw", "home", "12", "9999999999", ""] {
        print("\nType a number or a word to get the translation and textonyms: \(move)")
        let inp = move.trimmingCharacters(in: .whitespaces).lowercased()
        if inp.isEmpty {
            print("Thank you")
            break
        }
        if inp.allSatisfy({ "23456789".contains($0) }) {
            if let words = dict[inp] {
                print("  Number \(inp) has the following textonyms in the dictionary: \(words.joined(separator: ", "))")
            } else {
                print("  Number \(inp) has no textonyms in the dictionary.")
            }
        } else if let num = textString(inp) {
            let words = dict[num] ?? []
            print("  Word \(inp) is\(words.contains(inp) ? "" : "n't") in the dictionary and is number \(num) with textonyms: \(words.joined(separator: ", "))")
        } else {
            print("  I don't understand '\(inp)'")
        }
    }
}

do {
    try findTextonyms("rsc/unixdict.txt")
} catch {
    print(error.localizedDescription)
}
