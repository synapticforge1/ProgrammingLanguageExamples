// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
for s in ["Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢"] {
    let numberOfBytesUTF8 = s.utf8.count
    let numberOfCodePoints = s.unicodeScalars.count
    print("\(s): \(numberOfBytesUTF8) bytes, \(numberOfCodePoints) characters")
}
