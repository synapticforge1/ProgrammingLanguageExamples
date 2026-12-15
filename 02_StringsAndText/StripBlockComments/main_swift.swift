// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code's Swift solution strips only non-nested comments, which the shared data does not allow). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

// Strips first nest of block comments
func commentStripper1(_ txt0: String, _ deliml: String, _ delimr: String) -> String {
  var txt = txt0
  var out = ""
  if let begin = txt.range(of: deliml) {
    out += String(txt[txt.startIndex..<begin.lowerBound])
    txt = String(txt[begin.upperBound...])
    txt = commentStripper1(txt, deliml, delimr)
    guard let end = txt.range(of: delimr) else {
      fatalError("Cannot find closing comment delimiter in " + txt)
    }
    out += String(txt[end.upperBound...])
  } else {
    out = txt
  }
  return out
}

// Strips nests of block comments
func stripBlocks(from str: String, open: String = "/*", close: String = "*/") -> String {
  var txt = str
  while txt.contains(open) {
    txt = commentStripper1(txt, open, close)
  }
  return txt
}

print("\nNON-NESTED BLOCK COMMENT EXAMPLE:")
var sample = [
  "  /**",
  "   * Some comments",
  "   * longer comments here that we can parse.",
  "   *",
  "   * Rahoo ",
  "   */",
  "   function subroutine() {",
  "    a = /* inline comment */ b + c ;",
  "   }",
  "   /*/ <-- tricky comments */",
  "",
  "   /**",
  "    * Another comment.",
  "    */",
  "    function something() {",
  "    }",
].joined(separator: "\n")
print(stripBlocks(from: sample))

print("\nNESTED BLOCK COMMENT EXAMPLE:")
sample = [
  "  /**",
  "   * Some comments",
  "   * longer comments here that we can parse.",
  "   *",
  "   * Rahoo ",
  "   *//*",
  "   function subroutine() {",
  "    a = /* inline comment */ b + c ;",
  "   }",
  "   /*/ <-- tricky comments */",
  "   */",
  "   /**",
  "    * Another comment.",
  "    */",
  "    function something() {",
  "    }",
].joined(separator: "\n")
print(stripBlocks(from: sample))
