// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from scriptedInput instead of the keyboard, and the start word is fixed.
let startWord = "boat"
let scriptedInput = ["alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty"]
var scriptPos = 0

// Stand-in for readLine(): print the prompt and the next scripted line.
func readScripted(_ prompt: String) -> String {
    let line = scriptedInput[scriptPos]
    scriptPos += 1
    print(prompt + line)
    return line
}

func isWordLine(_ w: [UInt8]) -> Bool {
    return w.count >= 3 && w.allSatisfy { $0 >= 97 && $0 <= 122 }
}

func loadDictionary(_ fname: String) -> Set<String> {
    guard let data = FileManager.default.contents(atPath: fname) else {
        print("File not found: \(fname)")
        return []
    }
    var dic = Set<String>()
    for part in data.split(separator: 10, omittingEmptySubsequences: false) {
        var bytes = Array(part)
        // trim whitespace (spaces, tabs, CR) and lower-case ASCII
        while let l = bytes.last, l == 13 || l == 32 || l == 9 { bytes.removeLast() }
        while let f = bytes.first, f == 32 || f == 9 { bytes.removeFirst() }
        bytes = bytes.map { $0 >= 65 && $0 <= 90 ? $0 + 32 : $0 }
        if isWordLine(bytes) { dic.insert(String(decoding: bytes, as: UTF8.self)) }
    }
    return dic
}

func capitalize(_ s: String) -> String {
    return s.prefix(1).uppercased() + s.dropFirst().lowercased()
}

func getPlayers() -> [String] {
    let names = readScripted("Space separated list of contestants (leave empty for single player): ")
        .trimmingCharacters(in: .whitespaces)
    if names.isEmpty { return ["User"] }
    return names.split(separator: " ", omittingEmptySubsequences: true).map { capitalize(String($0)) }
}

func isWordiff(_ wordiffs: [String], _ word: String, _ dic: Set<String>, _ comment: Bool = true) -> Bool {
    if !dic.contains(word) {
        if comment { print("That word is not in my dictionary") }
        return false
    }
    if wordiffs.contains(word) {
        if comment { print("That word was already used.") }
        return false
    }
    let prev = wordiffs[wordiffs.count - 1]
    let w = Array(word.utf8), p = Array(prev.utf8)
    if w.count < p.count {
        var ans = false
        for i in 0..<p.count {
            var t = p
            t.remove(at: i)
            if t == w { ans = true; break }
        }
        if !ans && comment { print("Word is not derived by removal of one letter.") }
        return ans
    } else if w.count > p.count {
        var diff = [Int](repeating: 0, count: 26)
        for c in w { diff[Int(c) - 97] += 1 }
        for c in p { diff[Int(c) - 97] -= 1 }
        let extra = diff.filter { $0 > 0 }.reduce(0, +)
        if extra != 1 {
            if comment { print("More than one character insertion difference.") }
            return false
        }
        var ans = false
        for i in 0..<w.count {
            var t = w
            t.remove(at: i)
            if t == p { ans = true; break }
        }
        if !ans && comment { print("Word is not derived by insertion of one letter.") }
        return ans
    }
    var diffcount = 0
    for i in 0..<w.count where w[i] != p[i] { diffcount += 1 }
    if diffcount != 1 {
        if comment { print("More or less than exactly one character changed.") }
        return false
    }
    return true
}

// Valid alternative words, in alphabetical order, at most `limit` of them.
func couldHaveGot(_ wordiffs: [String], _ dic: Set<String>, _ limit: Int = 10) -> [String] {
    var found = Array(dic.filter { !wordiffs.contains($0) && isWordiff(wordiffs, $0, dic, false) })
    found.sort { Array($0.utf8).lexicographicallyPrecedes(Array($1.utf8)) }
    return Array(found.prefix(limit))
}

print("--- WELCOME TO WORDIFF ---")
print("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.")
print("Example: CAT -> COAT -> BOAT -> BOT")
print(String(repeating: "-", count: 26))

print("Initializing dictionary...")
let dic = loadDictionary("rsc/words.txt")
if dic.isEmpty {
    print("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.")
} else {
    // The start word must be three or four letters long
    precondition(dic.contains(startWord) && (startWord.count == 3 || startWord.count == 4))
    var wordiffs = [startWord]

    let players = getPlayers()
    print("\nStarting word: \(startWord)")

    var turn = 0
    while true {
        let name = players[turn % players.count]
        turn += 1
        let word = readScripted("\(name) (\(wordiffs[wordiffs.count - 1])): ")
            .trimmingCharacters(in: .whitespaces).lowercased()
        if isWordiff(wordiffs, word, dic) {
            wordiffs.append(word)
        } else {
            print("\nGAME OVER \(name)!")
            let suggestions = couldHaveGot(wordiffs, dic)
            if !suggestions.isEmpty {
                print("You could have used: " + suggestions.joined(separator: ", "))
            }
            break
        }
    }
}
