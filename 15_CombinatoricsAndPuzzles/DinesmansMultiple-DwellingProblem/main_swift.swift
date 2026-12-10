// Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let names = ["Baker", "Cooper", "Fletcher", "Miller", "Smith"]

func permutations(_ items: [Int]) -> [[Int]] {
    if items.count <= 1 { return [items] }
    var result: [[Int]] = []
    for i in 0..<items.count {
        var rest = items
        let head = rest.remove(at: i)
        for p in permutations(rest) {
            result.append([head] + p)
        }
    }
    return result
}

var found = false
for p in permutations([1, 2, 3, 4, 5]) {
    let (b, c, f, m, s) = (p[0], p[1], p[2], p[3], p[4])
    if b != 5 && c != 1 && f != 1 && f != 5 && c < m && abs(s - f) > 1 && abs(c - f) > 1 {
        for (name, floor) in zip(names, p) {
            print("\(name) \(floor)")
        }
        found = true
        break
    }
}
if !found {
    print("No solution found.")
}
