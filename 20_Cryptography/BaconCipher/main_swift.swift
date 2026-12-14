// Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let codes: [Character: String] = [
    "a": "AAAAA", "b": "AAAAB", "c": "AAABA", "d": "AAABB", "e": "AABAA",
    "f": "AABAB", "g": "AABBA", "h": "AABBB", "i": "ABAAA", "j": "ABAAB",
    "k": "ABABA", "l": "ABABB", "m": "ABBAA", "n": "ABBAB", "o": "ABBBA",
    "p": "ABBBB", "q": "BAAAA", "r": "BAAAB", "s": "BAABA", "t": "BAABB",
    "u": "BABAA", "v": "BABAB", "w": "BABBA", "x": "BABBB", "y": "BBAAA",
    "z": "BBAAB", " ": "BBBAA",  // use " " to denote any non-letter
]

func baconEncode(_ plainText: String, _ message: String) -> String {
    var et = ""
    for c in plainText.lowercased() {
        if c >= "a" && c <= "z" {
            et += codes[c]!
        } else {
            et += codes[" "]!
        }
    }
    let bits = Array(et)
    var out = ""
    var count = 0
    for c in message.lowercased() {
        if c >= "a" && c <= "z" {
            if bits[count] == "A" {
                out.append(c)
            } else {
                out += c.uppercased()  // upper case equivalent
            }
            count += 1
            if count == bits.count { break }
        } else {
            out.append(c)
        }
    }
    return out
}

func baconDecode(_ message: String) -> String {
    var et: [Character] = []
    for c in message {
        if c >= "a" && c <= "z" {
            et.append("A")
        } else if c >= "A" && c <= "Z" {
            et.append("B")
        }
    }
    var out = ""
    var i = 0
    while i + 5 <= et.count {
        let quintet = String(et[i..<i + 5])
        for (k, v) in codes where v == quintet {
            out.append(k)
            break
        }
        i += 5
    }
    return out
}

let plainText = "the quick brown fox jumps over the lazy dog"
let message = "bacon's cipher is a method of steganography created by francis bacon. " +
    "this task is to implement a program for encryption and decryption of " +
    "plaintext using the simple alphabet of the baconian cipher or some " +
    "other kind of representation of this alphabet (make anything signify anything). " +
    "the baconian alphabet may optionally be extended to encode all lower " +
    "case characters individually and/or adding a few punctuation characters " +
    "such as the space."
let cipherText = baconEncode(plainText, message)
print("Cipher text ->\n\(cipherText)")
let decodedText = baconDecode(cipherText)
print("\nHidden text ->\n\(decodedText)")
