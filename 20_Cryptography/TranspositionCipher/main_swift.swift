// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_py.py.
func encryptTransposition(_ key: Int, _ message: String) -> String {
    var padded = Array(message.filter { $0 != " " })
    let rows = (padded.count + key - 1) / key
    while padded.count < rows * key { padded.append("X") }
    var ciphertext = ""
    for col in 0..<key {
        for row in 0..<rows {
            ciphertext.append(padded[col + row * key])
        }
    }
    return ciphertext
}

func decryptTransposition(_ key: Int, _ ciphertext: String) -> String {
    let chars = Array(ciphertext)
    let rows = (chars.count + key - 1) / key
    var grid = [Character](repeating: " ", count: chars.count)
    var idx = 0
    for col in 0..<key {
        for row in 0..<rows {
            let index = col + row * key
            if idx < chars.count {
                grid[index] = chars[idx]
                idx += 1
            }
        }
    }
    return String(grid)
}

let key = 4
let original = "MEETMEATTHEPARK"
let encrypted = encryptTransposition(key, original)
let decrypted = decryptTransposition(key, encrypted)
print("Key:       \(key)")
print("Original:  \(original)")
print("Encrypted: \(encrypted)")
print("Decrypted: \(decrypted)")
