// Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift prints a Double such as -2.0 as "-2.0" and 29556.0 as "29556.0", like Python.
typealias Matrix = [[Double]]

func johnsonTrotter(_ n: Int) -> ([[Int]], [Int]) {
    var p = Array(0..<n)  // permutation
    var q = Array(0..<n)  // inverse permutation
    var d = [Int](repeating: -1, count: n)  // direction = 1 or -1
    var sign = 1
    var perms: [[Int]] = []
    var signs: [Int] = []

    func permute(_ k: Int) {
        if k >= n {
            perms.append(p)
            signs.append(sign)
            sign *= -1
            return
        }
        permute(k + 1)
        for _ in 0..<k {
            let z = p[q[k] + d[k]]
            p[q[k]] = z
            p[q[k] + d[k]] = k
            q[z] = q[k]
            q[k] += d[k]
            permute(k + 1)
        }
        d[k] *= -1
    }

    permute(0)
    return (perms, signs)
}

func determinant(_ m: Matrix) -> Double {
    let (sigmas, signs) = johnsonTrotter(m.count)
    var sum = 0.0
    for (i, sigma) in sigmas.enumerated() {
        var prod = 1.0
        for (j, s) in sigma.enumerated() { prod *= m[j][s] }
        sum += Double(signs[i]) * prod
    }
    return sum
}

func permanent(_ m: Matrix) -> Double {
    let (sigmas, _) = johnsonTrotter(m.count)
    var sum = 0.0
    for sigma in sigmas {
        var prod = 1.0
        for (i, s) in sigma.enumerated() { prod *= m[i][s] }
        sum += prod
    }
    return sum
}

let matrices: [Matrix] = [
    [[1.0]],
    [[1.0, 2.0], [3.0, 4.0]],
    [[2.0, 9.0, 4.0], [7.0, 5.0, 3.0], [6.0, 1.0, 8.0]],
    [[1.0, 2.0, 3.0, 4.0], [4.0, 5.0, 6.0, 7.0], [7.0, 8.0, 9.0, 10.0], [10.0, 11.0, 12.0, 13.0]],
]
for m in matrices {
    print("m\(m.count) -> ")
    print("  determinant = \(determinant(m))")
    print("  permanent   = \(permanent(m))\n")
}
