// Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift's XML classes live in FoundationXML (libxml2), which this toolchain does not link, so a small hand-written DOM and serializer are used.

// A minimal DOM: an element has a name, text and child elements.
final class Node {
    let name: String
    let text: String
    var children: [Node] = []
    init(_ name: String, _ text: String = "") {
        self.name = name
        self.text = text
    }
    func appendChild(_ c: Node) { children.append(c) }
}

// Pretty-print like Python's minidom: text-only elements stay on one line.
func serialize(_ n: Node, _ depth: Int, _ lines: inout [String]) {
    let pad = String(repeating: " ", count: 4 * depth)
    if n.children.isEmpty {
        lines.append("\(pad)<\(n.name)>\(n.text)</\(n.name)>")
        return
    }
    lines.append("\(pad)<\(n.name)>")
    for c in n.children { serialize(c, depth + 1, &lines) }
    lines.append("\(pad)</\(n.name)>")
}

let root = Node("root")
root.appendChild(Node("element", "Some text here"))
var lines: [String] = []
serialize(root, 0, &lines)
print("<?xml version=\"1.0\" ?>")
for l in lines { print(l) }
