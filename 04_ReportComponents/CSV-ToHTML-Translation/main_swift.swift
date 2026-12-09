// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let csv = """
Character,Speech
The multitude,The messiah! Show us the messiah!
Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>
The multitude,Who are you?
Brians mother,I'm his mother; that's who!
The multitude,Behold his mother! Behold his mother!
"""

func escape(_ s: String) -> String {
    return s.replacingOccurrences(of: "&", with: "&amp;")
        .replacingOccurrences(of: "<", with: "&lt;")
        .replacingOccurrences(of: ">", with: "&gt;")
}

func csvToHtml(_ text: String) -> String {
    var out = "<TABLE border=\"1\" summary=\"csv2html extra program output\">\n  <THEAD bgcolor=\"yellow\">\n"
    for (i, line) in text.split(separator: "\n", omittingEmptySubsequences: false).enumerated() {
        let tag = i == 0 ? "TH" : "TD"
        if i == 1 { out += "  </THEAD>\n  <TBODY bgcolor=\"orange\">\n" }
        out += "    <TR>\n"
        for cell in line.split(separator: ",", omittingEmptySubsequences: false) {
            out += "      <\(tag)>\(escape(String(cell)))</\(tag)>\n"
        }
        out += "    </TR>\n"
    }
    return out + "  </TBODY>\n</TABLE>\n"
}

print(csvToHtml(csv), terminator: "")
