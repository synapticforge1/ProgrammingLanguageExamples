// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// nest form: a name and a (possibly empty) list of child nodes
struct Node: Equatable {
    var name: String
    var children: [Node] = []
}

// indent form: an ordered list of (depth, name)
typealias Item = (depth: Int, name: String)

func toIndent(_ node: Node, _ depth: Int, _ flat: inout [Item]) {
    flat.append((depth, node.name))
    for child in node.children { toIndent(child, depth + 1, &flat) }
}

// Consumes the items at this depth from pos on, adding them (and their descendants) to parent.
func toNest(_ flat: [Item], _ pos: inout Int, _ depth: Int, _ parent: inout Node) {
    while pos < flat.count && flat[pos].depth == depth {
        var child = Node(name: flat[pos].name)
        pos += 1
        toNest(flat, &pos, depth + 1, &child)
        parent.children.append(child)
    }
}

// Python repr of a nest node: ('name', [child, ...])
func repr(_ n: Node) -> String { "('\(n.name)', \(reprList(n.children)))" }
func reprList(_ kids: [Node]) -> String { "[" + kids.map(repr).joined(separator: ", ") + "]" }

// pprint with width 25: break what does not fit
func pp(_ n: Node, _ indent: Int, _ allow: Int) -> String {
    let r = repr(n)
    if r.count <= 25 - indent - allow { return r }
    return "('\(n.name)',\n" + String(repeating: " ", count: indent + 1) + ppList(n.children, indent + 1, allow + 1) + ")"
}

func ppList(_ kids: [Node], _ indent: Int, _ allow: Int) -> String {
    let r = reprList(kids)
    if r.count <= 25 - indent - allow { return r }
    let parts = kids.enumerated().map { (i, k) in pp(k, indent + 1, i == kids.count - 1 ? allow + 1 : 1) }
    return "[" + parts.joined(separator: ",\n" + String(repeating: " ", count: indent + 1)) + "]"
}

func ppIndent(_ flat: [Item]) -> String {
    let items = flat.map { "(\($0.depth), '\($0.name)')" }
    let one = "[" + items.joined(separator: ", ") + "]"
    return one.count <= 25 ? one : "[" + items.joined(separator: ",\n ") + "]"
}

print("Start Nest format:")
let nest = Node(name: "RosettaCode", children: [
    Node(name: "rocks", children: [Node(name: "code"), Node(name: "comparison"), Node(name: "wiki")]),
    Node(name: "mocks", children: [Node(name: "trolling")]),
])
print(pp(nest, 0, 0))

print("\n... To Indent format:")
var asInd: [Item] = []
toIndent(nest, 0, &asInd)
print(ppIndent(asInd))

print("\n... To Nest format:")
var root = Node(name: asInd[0].name)
var pos = 1
toNest(asInd, &pos, 1, &root)
print(pp(root, 0, 0))

if nest != root { print("Whoops round-trip issues") }
