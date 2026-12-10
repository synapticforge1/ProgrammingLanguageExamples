// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data (words split by hand over Unicode scalars, ties in first-seen order). See ATTRIBUTION.md.
import Foundation

func printTopWords(path: String, count: Int) throws {
    // load file contents into a string
    let text = try String(contentsOfFile: path, encoding: String.Encoding.utf8)
    var index = [String: Int]()
    var words = [String]()
    var counts = [Int]()
    // split text into words (letters, digits and underscore, like Python's \w), lowercase them and count
    func add(_ scalars: String.UnicodeScalarView) {
        let word = String(scalars).lowercased()
        if let i = index[word] {
            counts[i] += 1
        } else {
            index[word] = words.count
            words.append(word)
            counts.append(1)
        }
    }
    let wordChars = CharacterSet.alphanumerics
    var current = String.UnicodeScalarView()
    for s in text.unicodeScalars {
        if s == "_" || wordChars.contains(s) {
            current.append(s)
        } else if !current.isEmpty {
            add(current)
            current = String.UnicodeScalarView()
        }
    }
    if !current.isEmpty { add(current) }
    // sort words by number of occurrences; ties keep first-seen order
    let order = (0..<words.count).sorted { counts[$0] != counts[$1] ? counts[$0] > counts[$1] : $0 < $1 }
    func pad(_ s: String, _ w: Int) -> String {
        String(repeating: " ", count: max(0, w - s.count)) + s
    }
    print("\(pad("WORD", 10)) \(pad("COUNT", 6))")
    for i in order.prefix(count) {
        print("\(pad(words[i], 10)) \(pad(String(counts[i]), 6))")
    }
}

do {
    try printTopWords(path: "rsc/les_mis_135-0.txt", count: 10)
} catch {
    print(error.localizedDescription)
}
