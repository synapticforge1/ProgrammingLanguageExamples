// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

func removeComments(_ line: String, _ sep: String) -> String {
    var result = line
    for s in sep {
        if let i = result.firstIndex(of: s) {
            result = String(result[..<i])
        }
    }
    return result.trimmingCharacters(in: .whitespacesAndNewlines)
}

print(removeComments("apples ; pears # and bananas", ";#"))
print(removeComments("apples ; pears # and bananas", "!"))
