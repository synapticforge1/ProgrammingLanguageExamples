// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift's FoundationXML (libxml2) does not link in this WSL Ubuntu (libxml2 is .so.16, Swift 6.4 wants .so.2), so a
// small hand-written tag search stands in for the three XPath queries: it handles plain elements and attributes only.
import Foundation

let text = try String(contentsOfFile: "rsc/test3.xml", encoding: .utf8)

// The next "<tag" start tag at or after `from`; the name must end there (space, ">" or "/").
func findOpen(_ tag: String, from: String.Index) -> Range<String.Index>? {
    var pos = from
    while let r = text.range(of: "<" + tag, range: pos..<text.endIndex) {
        if r.upperBound < text.endIndex, " >/\n\t\r".contains(text[r.upperBound]) { return r }
        pos = r.upperBound
    }
    return nil
}

// Every start tag of an element called `tag`, in document order (the XPath //tag).
func findAll(_ tag: String) -> [Range<String.Index>] {
    var found: [Range<String.Index>] = []
    var pos = text.startIndex
    while let r = findOpen(tag, from: pos) {
        found.append(r)
        pos = r.upperBound
    }
    return found
}

func startTagEnd(_ open: Range<String.Index>) -> String.Index {
    return text.range(of: ">", range: open.upperBound..<text.endIndex)!.lowerBound
}

// The value of attribute `name` in the start tag.
func attribute(_ open: Range<String.Index>, _ name: String) -> String {
    let tag = text[open.upperBound..<startTagEnd(open)]
    guard let a = tag.range(of: " " + name + "=\"") else { return "" }
    let rest = tag[a.upperBound...]
    return String(rest[..<rest.range(of: "\"")!.lowerBound])
}

// The text between the start tag and the next "<" (the text() of a leaf element).
func innerText(_ open: Range<String.Index>) -> String {
    let from = text.index(after: startTagEnd(open))
    let to = text.range(of: "<", range: from..<text.endIndex)!.lowerBound
    return String(text[from..<to])
}

// //item[1]: the first item
let item = findAll("item")[0]
print("For the first item :  upc = \(attribute(item, "upc")) and stock = \(attribute(item, "stock"))")

// //price/text()
print("\nThe prices of each item are : ", terminator: "")
for p in findAll("price") {
    print("\(innerText(p))  ", terminator: "")
}
print("")

// //name
print("\nThe names of each item are as follows :")
for n in findAll("name") {
    print("  \(innerText(n))")
}
