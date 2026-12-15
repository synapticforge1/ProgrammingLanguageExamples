// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for current Swift (advancedBy, characters and substringWithRange are gone). See ATTRIBUTION.md.
import Foundation

let string = "abcdefgh"
let (n, m) = (2, 3)

// Starting from n characters in and of m length.
do {
  let start = string.index(string.startIndex, offsetBy: n - 1)
  let end = string.index(start, offsetBy: m)
  print(string[start..<end])
}

// Starting from n characters in, up to the end of the string.
do {
  print(String(string.dropFirst(n - 1)))
}

// Whole string minus last character.
do {
  print(String(string.dropLast()))
}

// Starting from a known character within the string and of m length.
do {
  let character = Character("d")
  guard let characterIndex = string.firstIndex(of: character) else {
    fatalError("Index of '\(character)' character not found.")
  }
  let endIndex = string.index(characterIndex, offsetBy: m)
  print(string[characterIndex..<endIndex])
}

// Starting from a known substring within the string and of m length.
do {
  let substring = "cd"
  guard let range = string.range(of: substring) else {
    fatalError("Range of substring \(substring) not found")
  }
  let start = range.lowerBound
  let end = string.index(start, offsetBy: m)
  print(string[start..<end])
}
