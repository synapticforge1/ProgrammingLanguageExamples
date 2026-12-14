// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Transliterated from main_java.java (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

struct Bifid {
    let n: Int
    var grid: [[Character]] = []
    var coordinates: [Character: (Int, Int)] = [:]

    init(_ n: Int, _ text: String) {
        precondition(text.count == n * n, "Incorrect length of text")
        self.n = n
        let chars = Array(text)
        for row in 0..<n {
            var cells: [Character] = []
            for col in 0..<n {
                let ch = chars[row * n + col]
                cells.append(ch)
                coordinates[ch] = (row, col)
            }
            grid.append(cells)
        }
        if n == 5 {
            coordinates["J"] = coordinates["I"]
        }
    }

    // Letters that are not in the square (spaces) are ignored.
    func encrypt(_ text: String) -> String {
        var rowOne: [Int] = []
        var rowTwo: [Int] = []
        for ch in text {
            if let c = coordinates[ch] {
                rowOne.append(c.0)
                rowTwo.append(c.1)
            }
        }
        rowOne += rowTwo
        var result = ""
        var i = 0
        while i + 1 < rowOne.count {
            result.append(grid[rowOne[i]][rowOne[i + 1]])
            i += 2
        }
        return result
    }

    func decrypt(_ text: String) -> String {
        var row: [Int] = []
        for ch in text {
            if let c = coordinates[ch] {
                row.append(c.0)
                row.append(c.1)
            }
        }
        let middle = row.count / 2
        var result = ""
        for i in 0..<middle {
            result.append(grid[row[i]][row[middle + i]])
        }
        return result
    }

    // Prints the square the way Python's pprint prints a tuple of tuples.
    func display() {
        for r in 0..<n {
            let cells = grid[r].map { "'\($0)'" }.joined(separator: ", ")
            print((r == 0 ? "((" : " (") + cells + (r == n - 1 ? "))" : "),"))
        }
    }
}

func runTest(_ bifid: Bifid, _ message: String) {
    bifid.display()
    print("Message  : \(message)")
    let encrypted = bifid.encrypt(message)
    print("Encrypted: \(encrypted)")
    print("Decrypted: \(bifid.decrypt(encrypted))")
    print("")
}

let text = "The invasion will start on the first of January"
let typical = Bifid(5, "ABCDEFGHIKLMNOPQRSTUVWXYZ")
let example = Bifid(5, "BGWKZQPNDSIOAXEFCLUMTHYVR")
let playfire = Bifid(5, "PLAYFIREXMBCDGHKNOQSTUVWZ")
let alnum = Bifid(6, "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")

runTest(typical, "ATTACKATDAWN")
runTest(example, "FLEEATONCE")
runTest(typical, "FLEEATONCE")
runTest(playfire, text.uppercased().replacingOccurrences(of: "J", with: "I"))
runTest(alnum, text.uppercased())
