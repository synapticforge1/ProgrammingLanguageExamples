// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Transliterated from main_py.py (rewritten for the shared test data; not derived from the Rosetta Code Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let ACC = ["À", "A", "Á", "A", "Â", "A", "Ã", "A", "Ä", "A", "Å", "A", "Ç", "C", "È", "E", "É", "E", "Ê", "E", "Ë", "E", "Ì", "I", "Í", "I", "Î", "I", "Ï", "I", "Ñ", "N", "Ò", "O", "Ó", "O", "Ô", "O", "Õ", "O", "Ö", "O", "Ø", "O", "Ù", "U", "Ú", "U", "Û", "U", "Ü", "U", "Ý", "Y", "Ÿ", "Y", "à", "a", "á", "a", "â", "a", "ã", "a", "ä", "a", "å", "a", "ç", "c", "è", "e", "é", "e", "ê", "e", "ë", "e", "ì", "i", "í", "i", "î", "i", "ï", "i", "ñ", "n", "ò", "o", "ó", "o", "ô", "o", "õ", "o", "ö", "o", "ø", "o", "ù", "u", "ú", "u", "û", "u", "ü", "u", "ý", "y", "ÿ", "y"]
let LIG = ["Æ", "AE", "Ĳ", "IJ", "Œ", "OE", "æ", "ae", "ĳ", "ij", "œ", "oe"]
let MISC = ["ß", "ss", "ſ", "s", "ʒ", "s"]

func replacePairs(_ s: String, _ p: [String]) -> String {
    var r = s
    for i in stride(from: 0, to: p.count, by: 2) { r = r.replacingOccurrences(of: p[i], with: p[i + 1]) }
    return r
}

func regexReplace(_ s: String, _ pattern: String, _ f: (String) -> String) -> String {
    let re = try! NSRegularExpression(pattern: pattern)
    let ns = s as NSString
    var out = ""
    var last = 0
    for m in re.matches(in: s, range: NSRange(location: 0, length: ns.length)) {
        out += ns.substring(with: NSRange(location: last, length: m.range.location - last))
        out += f(ns.substring(with: m.range))
        last = m.range.location + m.range.length
    }
    return out + ns.substring(from: last)
}

func selector1(_ s: String) -> String { String(s.drop(while: { $0 == " " })) }
func selector2(_ s: String) -> String { regexReplace(s, " {2,}") { _ in " " } }
func selector3(_ s: String) -> String { regexReplace(s, "\\s") { _ in " " } }
func selector4(_ s: String) -> String { s.lowercased() }
func selector5(_ s: String) -> String {
    regexReplace(s, "\\d+") { String(repeating: "0", count: 20 - $0.count) + $0 }
}
func selector6(_ s: String) -> String {
    let l = s.lowercased()
    for p in ["the ", "an ", "a "] where l.hasPrefix(p) { return String(s.dropFirst(p.count)) }
    return s
}
func selector7(_ s: String) -> String { replacePairs(s, ACC).lowercased() }
func selector8(_ s: String) -> String { replacePairs(s, LIG) }
func selector9(_ s: String) -> String { replacePairs(s, MISC) }

func display(_ s: String) -> String {
    var r = ""
    for u in s.unicodeScalars {
        switch u.value {
        case 9: r += "\\t"
        case 10: r += "\\n"
        case 11: r += "\\u000b"
        case 12: r += "\\u000c"
        case 13: r += "\\r"
        default: r.unicodeScalars.append(u)
        }
    }
    return r
}

let lists: [([String], (String) -> String)] = [
    (["ignore leading spaces: 2-2", " ignore leading spaces: 2-1", "  ignore leading spaces: 2+0", "   ignore leading spaces: 2+1"], selector1),
    (["ignore m.a.s spaces: 2-2", "ignore m.a.s  spaces: 2-1", "ignore m.a.s   spaces: 2+0", "ignore m.a.s    spaces: 2+1"], selector2),
    (["Equiv. spaces: 3-3", "Equiv.\rspaces: 3-2", "Equiv.\u{0C}spaces: 3-1", "Equiv.\u{0B}spaces: 3+0", "Equiv.\nspaces: 3+1", "Equiv.\tspaces: 3+2"], selector3),
    (["cASE INDEPENENT: 3-2", "caSE INDEPENENT: 3-1", "casE INDEPENENT: 3+0", "case INDEPENENT: 3+1"], selector4),
    (["foo100bar99baz0.txt", "foo100bar10baz0.txt", "foo1000bar99baz10.txt", "foo1000bar99baz9.txt"], selector5),
    (["The Wind in the Willows", "The 40th step more", "The 39 steps", "Wanda"], selector6),
    (["Equiv. ý accents: 2-2", "Equiv. Ý accents: 2-1", "Equiv. y accents: 2+0", "Equiv. Y accents: 2+1"], selector7),
    (["Ĳ ligatured ij", "no ligature"], selector8),
    (["Start with an ʒ: 2-2", "Start with an ſ: 2-1", "Start with an ß: 2+0", "Start with an s: 2+1"], selector9),
]

print("The 9 string lists, sorted 'naturally':\n")
for (i, (data, sel)) in lists.enumerated() {
    if i > 0 { print("") }
    let keyed = data.map { (sel($0), $0) }.sorted { Array($0.0.utf8).lexicographicallyPrecedes(Array($1.0.utf8)) }
    for (_, s) in keyed { print("'\(i == 2 ? display(s) : s)'") }
}
