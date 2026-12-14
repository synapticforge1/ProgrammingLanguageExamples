// Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
enum PlayfairOption { case noQ, iEqualsJ }

struct Playfair {
    let pfo: PlayfairOption
    var table = [[Character]](repeating: [Character](repeating: " ", count: 5), count: 5)

    init(keyword: String, pfo: PlayfairOption) {
        self.pfo = pfo
        // Build table.
        var used = [Bool](repeating: false, count: 26)
        if pfo == .noQ {
            used[16] = true // Q used
        } else {
            used[9] = true // J used
        }
        let alphabet = Array(keyword.uppercased() + "ABCDEFGHIJKLMNOPQRSTUVWXYZ")
        var i = 0, j = 0
        for c in alphabet {
            guard let a = c.asciiValue, a >= 65, a <= 90 else { continue }
            let d = Int(a) - 65
            if !used[d] {
                table[i][j] = c
                used[d] = true
                j += 1
                if j == 5 {
                    i += 1
                    if i == 5 { break } // table has been filled
                    j = 0
                }
            }
        }
    }

    func getCleanText(_ plainText: String) -> String {
        var clean: [Character] = []
        var prev: Character = "\0"
        for var next in plainText.uppercased() {
            guard let a = next.asciiValue, a >= 65, a <= 90 else { continue }
            if next == "Q" && pfo == .noQ { continue }
            if next == "J" && pfo == .iEqualsJ { next = "I" }
            if next == prev { clean.append("X") }
            clean.append(next)
            prev = next
        }
        if clean.count % 2 == 1 {
            // Dangling letter at end so add another letter to complete digram.
            clean.append(clean[clean.count - 1] != "X" ? "X" : "Z")
        }
        return String(clean)
    }

    func findChar(_ c: Character) -> (Int, Int) {
        for i in 0..<5 {
            for j in 0..<5 where table[i][j] == c {
                return (i, j)
            }
        }
        return (-1, -1)
    }

    func encode(_ plainText: String) -> String {
        let clean = Array(getCleanText(plainText))
        var cipher: [Character] = []
        var i = 0
        while i < clean.count {
            let (row1, col1) = findChar(clean[i])
            let (row2, col2) = findChar(clean[i + 1])
            if row1 == row2 {
                cipher.append(table[row1][(col1 + 1) % 5])
                cipher.append(table[row2][(col2 + 1) % 5])
            } else if col1 == col2 {
                cipher.append(table[(row1 + 1) % 5][col1])
                cipher.append(table[(row2 + 1) % 5][col2])
            } else {
                cipher.append(table[row1][col2])
                cipher.append(table[row2][col1])
            }
            if i < clean.count - 2 { cipher.append(" ") }
            i += 2
        }
        return String(cipher)
    }

    func decode(_ cipherText: String) -> String {
        let text = Array(cipherText)
        var decoded: [Character] = []
        var i = 0
        // cipherText will include spaces so we need to skip them.
        while i < text.count {
            let (row1, col1) = findChar(text[i])
            let (row2, col2) = findChar(text[i + 1])
            if row1 == row2 {
                decoded.append(table[row1][(col1 + 4) % 5])
                decoded.append(table[row2][(col2 + 4) % 5])
            } else if col1 == col2 {
                decoded.append(table[(row1 + 4) % 5][col1])
                decoded.append(table[(row2 + 4) % 5][col2])
            } else {
                decoded.append(table[row1][col2])
                decoded.append(table[row2][col1])
            }
            if i < text.count - 3 { decoded.append(" ") }
            i += 3
        }
        return String(decoded)
    }

    func printTable() {
        print("The table to be used is :\n")
        for row in table {
            print(row.map { String($0) }.joined(separator: " "))
        }
    }
}

// Fixed input (the task's example).
let pf = Playfair(keyword: "Playfair example", pfo: .iEqualsJ) // J = I
pf.printTable()
let encoded = pf.encode("Hide the gold in...the TREESTUMP!!!")
print("\nEncoded text is : \(encoded)")
print("Decoded text is : \(pf.decode(encoded))")
