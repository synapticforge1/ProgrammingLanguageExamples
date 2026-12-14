// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let printable = Array("0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\u{0B}\u{0C}".utf8)

// shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
func minstdShuffle(_ s: [UInt8]) -> [UInt8] {
    var chars = s
    var state: UInt64 = 1
    var i = chars.count - 1
    while i > 0 {
        state = state * 48271 % 2147483647
        let j = Int(state % UInt64(i + 1))
        chars.swapAt(i, j)
        i -= 1
    }
    return chars
}

func encode(_ plaintext: [UInt8], _ key: [UInt8]) -> [UInt8] {
    return plaintext.map { key[printable.firstIndex(of: $0)!] }
}

func decode(_ ciphertext: [UInt8], _ key: [UInt8]) -> [UInt8] {
    return ciphertext.map { printable[key.firstIndex(of: $0)!] }
}

func text(_ b: [UInt8]) -> String { String(decoding: b, as: UTF8.self) }

let exampleKey = minstdShuffle(printable)
let original = Array("A simple example.".utf8)
let encoded = encode(original, exampleKey)
let decoded = decode(encoded, exampleKey)

print("The original is: " + text(original))
print("Encoding it with the key: " + text(exampleKey))
print("Gives: " + text(encoded))
print("Decoding it by the same key gives: " + text(decoded))
