// Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
var m = "0"
print(m)
for _ in 0..<6 {
    let flipped = String(m.map { $0 == "0" ? Character("1") : Character("0") })
    m += flipped
    print(m)
}
