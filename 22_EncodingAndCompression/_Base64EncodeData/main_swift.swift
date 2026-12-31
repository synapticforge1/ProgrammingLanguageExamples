// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Transliterated from main_kt.kt (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let data = FileManager.default.contents(atPath: "rsc/favicon.ico")!
print(data.base64EncodedString())
