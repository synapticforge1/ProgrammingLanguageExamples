// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation
// Python's pprint (width 9) is reproduced by format().
indirect enum Node {
    case leaf(Int)
    case list([Node])
}

// Python's to_tree: returns the index reached and the list built.
func toTree(_ x: [Int], _ start: Int, _ depth: Int) -> (Int, Node) {
    var index = start
    var soFar: [Node] = []
    while index < x.count {
        let this = x[index]
        if this == depth {
            soFar.append(.leaf(this))
        } else if this > depth {
            let (i, deeper) = toTree(x, index, depth + 1)
            index = i
            soFar.append(deeper)
        } else {
            index -= 1
            break
        }
        index += 1
    }
    return (index, .list(soFar))
}

func repr(_ n: Node) -> String {
    switch n {
    case .leaf(let v): return String(v)
    case .list(let items): return "[" + items.map(repr).joined(separator: ", ") + "]"
    }
}

// pprint's _format with width 9
func format(_ n: Node, _ indent: Int, _ allow: Int) -> String {
    let r = repr(n)
    if case .list(let items) = n, !items.isEmpty, r.count + indent + allow > 9 {
        var parts: [String] = []
        for (i, e) in items.enumerated() {
            parts.append(format(e, indent + 1, i == items.count - 1 ? allow + 1 : 1))
        }
        return "[" + parts.joined(separator: ",\n" + String(repeating: " ", count: indent + 1)) + "]"
    }
    return r
}

let exercises: [[Int]] = [
    [],
    [1, 2, 4],
    [3, 1, 3, 1],
    [1, 2, 3, 1],
    [3, 2, 1, 3],
    [3, 3, 3, 1, 1, 3, 3, 3],
]
for flat in exercises {
    let (_, nest) = toTree(flat, 0, 1)
    print("\(repr(.list(flat.map { Node.leaf($0) }))) NESTS TO: \(repr(nest))")
    print(" OR \(format(nest, 0, 0).replacingOccurrences(of: "\n", with: "\n    "))\n")
}
