// Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
extension String {
  func stripCharactersInSet(chars: [Character]) -> String {
    return String(self.filter { !chars.contains($0) })
  }
}

let aString = "She was a soul stripper. She took my heart!"
let chars: [Character] = ["a", "e", "i"]

print(aString.stripCharactersInSet(chars: chars))
