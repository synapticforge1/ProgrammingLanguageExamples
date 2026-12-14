// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import Foundation

func encode(_ scalar: UnicodeScalar) -> Data {
  return Data(String(scalar).utf8)
}

func decode(_ data: Data) -> UnicodeScalar? {
  guard let string = String(data: data, encoding: .utf8) else {
    assertionFailure("Failed to convert data to a valid String")
    return nil
  }
  assert(string.unicodeScalars.count == 1, "Data should contain one scalar!")
  return string.unicodeScalars.first
}

func padRight(_ s: String, _ width: Int) -> String {
  return s.count >= width ? s : s + String(repeating: " ", count: width - s.count)
}

// The Swift standard library has no Unicode character names (the Linux Foundation neither).
let names: [UInt32: String] = [
  0x41: "LATIN CAPITAL LETTER A",
  0xF6: "LATIN SMALL LETTER O WITH DIAERESIS",
  0x416: "CYRILLIC CAPITAL LETTER ZHE",
  0x20AC: "EURO SIGN",
  0x1D11E: "MUSICAL SYMBOL G CLEF",
]

print("Char  Name                                 Unicode  UTF-8         Decoded")
for scalar in "AöЖ€𝄞".unicodeScalars {
  let bytes = encode(scalar)
  let formattedBytes = bytes.map({ String(format: "%02X", $0) }).joined(separator: " ")
  let decoded = decode(bytes)!
  let cp = scalar.value
  let n = cp <= 0xFFFF ? 4 : 5
  let m = decoded.value <= 0xFFFF ? 12 : 11
  let hexCp = String(cp, radix: 16, uppercase: true)
  let cpText = String(repeating: "0", count: 5 - hexCp.count) + hexCp
  print("\(scalar)\(String(repeating: " ", count: n - 1))  \(padRight(names[cp]!, 35))  U+\(cpText)  \(padRight(formattedBytes, m))  \(decoded)")
}
