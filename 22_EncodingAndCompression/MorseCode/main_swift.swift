// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let eMs = 50 // element time in ms
let freq = 1280 // tone frequency in Hz
let rate = 44100

let ascii = Array("!\"$'()+,-./0123456789:;=?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_")
let codes = [
    "---.", ".-..-.", "...-..-", ".----.", "-.--.", "-.--.-", ".-.-.", "--..--", "-....-", ".-.-.-", "-..-.",
    "-----", ".----", "..---", "...--", "....-", ".....", "-....", "--...", "---..", "----.",
    "---...", "-.-.-.", "-...-", "..--..", ".--.-.",
    ".-", "-...", "-.-.", "-..", ".", "..-.", "--.", "....", "..", ".---", "-.-", ".-..", "--",
    "-.", "---", ".--.", "--.-", ".-.", "...", "-", "..-", "...-", ".--", "-..-", "-.--", "--..",
    "-.--.", "-.--.-", "..--.-",
]

var audio: [Int16] = []

// Integer-only samples (a triangle wave) so every language writes the same bytes.
func generateSegment(_ frequency: Int, _ durationMs: Int) {
    let count = rate * durationMs / 1000
    for i in 0..<count {
        var s = 0
        if frequency != 0 {
            let p = i * frequency % rate
            s = 2 * (p < 11025 ? p : p < 33075 ? 22050 - p : p - rate)
        }
        audio.append(Int16(s))
    }
}

func put(_ wav: inout [UInt8], _ v: Int, _ bytes: Int) {
    for i in 0..<bytes { wav.append(UInt8((v >> (8 * i)) & 255)) }
}

let message = "The red fox chased the black sheep."
print("Message: \(message)")
var shown = ""
for word in message.trimmingCharacters(in: .whitespaces).uppercased().split(separator: " ", omittingEmptySubsequences: false) {
    for ch in word {
        let code: String
        if let x = ascii.firstIndex(of: ch) { code = codes[x] } else { code = "?" }
        shown += code + " "
        for element in code {
            generateSegment(freq, element == "-" ? 3 * eMs : eMs)
            generateSegment(0, eMs) // gap inside a letter (1E)
        }
        generateSegment(0, 2 * eMs) // gap between letters (3E in all)
    }
    generateSegment(0, 4 * eMs) // gap between words (7E in all)
    shown += "   "
}
print(shown)

// RIFF/WAVE, PCM, 16-bit mono
let data = audio.count * 2
var wav: [UInt8] = Array("RIFF".utf8)
put(&wav, 36 + data, 4)
wav += Array("WAVEfmt ".utf8)
put(&wav, 16, 4); put(&wav, 1, 2); put(&wav, 1, 2); put(&wav, rate, 4); put(&wav, rate * 2, 4); put(&wav, 2, 2); put(&wav, 16, 2)
wav += Array("data".utf8)
put(&wav, data, 4)
for s in audio { put(&wav, Int(UInt16(bitPattern: s)), 2) }
var sum = 0
for b in wav { sum += Int(b) }
try Data(wav).write(to: URL(fileURLWithPath: "morse.wav"))
print("Wrote morse.wav: \(wav.count) bytes, checksum \(sum)")
