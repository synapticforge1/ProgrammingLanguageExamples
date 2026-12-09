// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
indirect enum Tree {
    case leaf(Int)
    case tuple([Tree])
}

func flat(_ t: Tree) -> String {
    switch t {
    case .leaf(let v): return String(v)
    case .tuple(let kids): return "(" + kids.map(flat).joined(separator: ", ") + ")"
    }
}

// A tuple prints "(", its elements one per line at one column further in, and ")".
func pprint(_ t: Tree, _ indent: Int = 0) -> String {
    switch t {
    case .leaf(let v): return String(v)
    case .tuple(let kids):
        let sep = ",\n" + String(repeating: " ", count: indent + 1)
        return "(" + kids.map { pprint($0, indent + 1) }.joined(separator: sep) + ")"
    }
}

func l(_ v: Int) -> Tree { .leaf(v) }
func t(_ kids: Tree...) -> Tree { .tuple(kids) }

let trees = [
    t(l(1), l(2), l(3), l(4), l(5), l(6), l(7), l(8)),
    t(l(1), t(t(l(2), l(3)), t(l(4), t(l(5), t(t(l(6), l(7)), l(8)))))),
    t(t(t(t(l(1), l(2)), l(3)), l(4)), l(5), l(6), l(7), l(8)),
]
for tree in trees {
    print("\nTree \(flat(tree)) can be pprint'd as:")
    print(pprint(tree))
}
