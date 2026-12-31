// Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
// Transliterated from main_ts.ts (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func rotationEqual(_ a: [Int], _ b: [Int]) -> Bool {
    let n = a.count
    for r in 0..<n {
        var ok = true
        for i in 0..<n where a[(r + i) % n] != b[i] {
            ok = false
            break
        }
        if ok { return true }
    }
    return false
}

/// Checks if two perimeters are equal by rotation or reflection.
func perimEqual(_ p1: [Int], _ p2: [Int]) -> Bool {
    if p1.count != p2.count { return false }
    if Set(p1) != Set(p2) { return false }
    if rotationEqual(p1, p2) { return true }
    return rotationEqual(p1, Array(p2.reversed()))
}

func sortedEdges(_ e: [(Int, Int)]) -> [(Int, Int)] {
    return e.sorted { $0.0 != $1.0 ? $0.0 < $1.0 : $0.1 < $1.1 }
}

/// Converts a collection of edges into an ordered perimeter sequence; nil when the format is invalid.
func edgeToPeriphery(_ e: [(Int, Int)]) -> [Int]? {
    var edges = sortedEdges(e)
    if edges.isEmpty { return [] }
    let first = edges.removeFirst()
    var p = [first.0, first.1]
    var last = first.1
    while !edges.isEmpty {
        var found = false
        for n in 0..<edges.count {
            let (i, j) = edges[n]
            if i == last {
                p.append(j)
                last = j
                edges.remove(at: n)
                found = true
                break
            } else if j == last {
                p.append(i)
                last = i
                edges.remove(at: n)
                found = true
                break
            }
        }
        if !found { return nil }
    }
    p.removeLast()
    return p
}

func listText(_ p: [Int]) -> String {
    return "[" + p.map { String($0) }.joined(separator: ", ") + "]"
}

print("Perimeter format equality checks:")
let eqChecks: [(String, [Int], String, [Int])] = [
    ("Q", [8, 1, 3], "R", [1, 3, 8]),
    ("U", [18, 8, 14, 10, 12, 17, 19], "V", [8, 14, 10, 12, 17, 19, 18]),
]
for (n1, p1, n2, p2) in eqChecks {
    print("  \(n1) \(perimEqual(p1, p2) ? "==" : "!=") \(n2)")
}

print("\nEdge to perimeter format translations:")
let edgeD: [(String, [(Int, Int)])] = [
    ("E", [(1, 11), (7, 11), (1, 7)]),
    ("F", [(11, 23), (1, 17), (17, 23), (1, 11)]),
    ("G", [(8, 14), (17, 19), (10, 12), (10, 14), (12, 17), (8, 18), (18, 19)]),
    ("H", [(1, 3), (9, 11), (3, 11), (1, 11)]),
]
for (name, edges) in edgeD {
    let result = edgeToPeriphery(edges)
    let shown = sortedEdges(edges).map { "(\($0.0), \($0.1))" }.joined(separator: ", ")
    print("  \(name): {\(shown)}\n     -> \(result.map(listText) ?? ">>>Error! Invalid edge format<<<")")
}
