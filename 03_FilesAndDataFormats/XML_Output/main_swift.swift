// Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
// Transliterated from main_cs.cs (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// FoundationXML needs libxml2, which is not installed in WSL here, so the elements are written by hand with entity substitution.
import Foundation

let names = ["April", "Tam O'Shanter", "Emily"]
let remarks = [
    "Bubbly: I'm > Tam and <= Emily",
    "Burns: \"When chapman billies leave the street ...\"",
    "Short & shrift",
]

func escapeText(_ s: String) -> String {
    return s.replacingOccurrences(of: "&", with: "&amp;")
        .replacingOccurrences(of: "<", with: "&lt;")
        .replacingOccurrences(of: ">", with: "&gt;")
}

func escapeAttribute(_ s: String) -> String {
    return escapeText(s).replacingOccurrences(of: "\"", with: "&quot;")
}

func charactersToXml(_ names: [String], _ remarks: [String]) -> String {
    var xml = "<CharacterRemarks>\n"
    for (name, remark) in zip(names, remarks) {
        xml += "    <Character name=\"\(escapeAttribute(name))\">\(escapeText(remark))</Character>\n"
    }
    return xml + "</CharacterRemarks>"
}

print(charactersToXml(names, remarks))
