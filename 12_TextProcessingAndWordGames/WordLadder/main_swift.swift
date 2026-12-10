// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import Foundation

func oneAway(string1: [Character], string2: [Character]) -> Bool {
    if string1.count != string2.count {
        return false
    }
    var result = false
    var i = 0
    while i < string1.count {
        if string1[i] != string2[i] {
            if result {
                return false
            }
            result = true
        }
        i += 1
    }
    return result
}

func wordLadder(words: [[Character]], from: String, to: String) {
    let fromCh = Array(from)
    let toCh = Array(to)
    var poss = words.filter{$0.count == fromCh.count}
    var queue: [[[Character]]] = [[fromCh]]
    var head = 0
    while head < queue.count {
        var curr = queue[head]
        head += 1
        let last = curr[curr.count - 1]
        let next = poss.filter{oneAway(string1: $0, string2: last)}
        if next.contains(toCh) {
            curr.append(toCh)
            print(curr.map{String($0)}.joined(separator: " -> "))
            return
        }
        poss.removeAll(where: {oneAway(string1: $0, string2: last)})
        for str in next {
            var temp = curr
            temp.append(str)
            queue.append(temp)
        }
    }
    print("\(from) can not be turned into \(to)")
}

do {
    let words = try String(contentsOfFile: "rsc/unixdict.txt", encoding: String.Encoding.ascii)
        .components(separatedBy: "\n")
        .map{$0.trimmingCharacters(in: .whitespaces).lowercased()}
        .filter{!$0.isEmpty}
        .map{Array($0)}
    wordLadder(words: words, from: "boy", to: "man")
    wordLadder(words: words, from: "girl", to: "lady")
    wordLadder(words: words, from: "john", to: "jane")
    wordLadder(words: words, from: "alien", to: "drool")
    wordLadder(words: words, from: "child", to: "adult")
} catch {
    print(error.localizedDescription)
}
