// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let fs = 44100
let noteSamples = 22050 // 500 ms
let fadeLen = 2205 // 50 ms
let names = ["C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"]
let semitones = [0, 2, 4, 5, 7, 9, 11, 12]

func le16(_ v: Int) -> [UInt8] { [UInt8(v & 255), UInt8((v >> 8) & 255)] }
func le32(_ v: Int) -> [UInt8] { le16(v & 65535) + le16((v >> 16) & 65535) }

var pcm = [UInt8]()
for k in 0..<names.count {
    let freq = 440.0 * pow(2.0, Double(semitones[k] - 9) / 12.0)
    print("\(names[k]) \(String(format: "%.2f", freq))")
    for i in 0..<noteSamples {
        var s = sin(freq * (Double(i) / Double(fs)) * 2 * Double.pi)
        if i >= noteSamples - fadeLen { s *= 1.0 - Double(i - (noteSamples - fadeLen)) / Double(fadeLen - 1) }
        pcm += le16(Int(Int16(s * 32767)) & 0xFFFF)
    }
}
var wav = [UInt8]("RIFF".utf8) + le32(36 + pcm.count) + [UInt8]("WAVEfmt ".utf8) + le32(16)
wav += le16(1) + le16(1) + le32(fs) + le32(fs * 2) + le16(2) + le16(16)
wav += [UInt8]("data".utf8) + le32(pcm.count) + pcm

if let dir = ProcessInfo.processInfo.environment["EXAMPLE_BUILD_DIR"], !dir.isEmpty {
    FileManager.default.createFile(atPath: dir + "/scale.wav", contents: Data(wav))
}
print("Samples: \(pcm.count / 2)")
print("WAV bytes: \(wav.count)")
