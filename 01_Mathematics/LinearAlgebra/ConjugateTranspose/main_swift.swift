// Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

struct Complex {
    var re: Double
    var im: Double
    func conjugate() -> Complex { return Complex(re: re, im: -im) }
    func plus(_ b: Complex) -> Complex { return Complex(re: re + b.re, im: im + b.im) }
    func times(_ b: Complex) -> Complex {
        return Complex(re: re * b.re - im * b.im, im: re * b.im + im * b.re)
    }
}

typealias Matrix = [[Complex]]

// C printf "%g" (6 significant digits) for the values here; plus = always show a sign
func fmtG(_ x: Double, _ plus: Bool) -> String {
    let sign = x.sign == .minus ? "-" : (plus ? "+" : "")
    let a = abs(x)
    if a == 0.0 { return sign + "0" }
    var t = a
    var e = 0
    while t >= 10.0 { t /= 10.0; e += 1 }
    while t < 1.0 { t *= 10.0; e -= 1 }
    var body = String(format: "%.\(max(0, 5 - e))f", a)
    if body.contains(".") {
        while body.hasSuffix("0") { body.removeLast() }
        if body.hasSuffix(".") { body.removeLast() }
    }
    return sign + body
}

func conjugateTranspose(_ m: Matrix) -> Matrix {
    return (0..<m[0].count).map { i in (0..<m.count).map { j in m[j][i].conjugate() } }
}

func mmul(_ ma: Matrix, _ mb: Matrix) -> Matrix {
    return (0..<ma.count).map { i in
        (0..<mb[0].count).map { j in
            var sum = Complex(re: 0, im: 0)
            for k in 0..<mb.count { sum = sum.plus(ma[i][k].times(mb[k][j])) }
            return sum
        }
    }
}

func mi(_ size: Int) -> Matrix {
    return (0..<size).map { i in (0..<size).map { j in Complex(re: i == j ? 1 : 0, im: 0) } }
}

func allNearSame(_ v: [Complex], _ eps: Double) -> Bool {
    return v.dropFirst().allSatisfy { abs(v[0].re - $0.re) < eps && abs(v[0].im - $0.im) < eps }
}

func isEqual(_ matrices: [Matrix], _ eps: Double = 1e-14) -> Bool {
    if !matrices.allSatisfy({ $0.count == matrices[0].count }) { return false }
    if !matrices.allSatisfy({ $0[0].count == matrices[0][0].count }) { return false }
    for s in 0..<matrices[0].count {
        for t in 0..<matrices[0][0].count {
            if !allNearSame(matrices.map { $0[s][t] }, eps) { return false }
        }
    }
    return true
}

func isHermitian(_ m: Matrix, _ ct: Matrix) -> Bool { return isEqual([m, ct]) }
func isNormal(_ m: Matrix, _ ct: Matrix) -> Bool { return isEqual([mmul(m, ct), mmul(ct, m)]) }
func isUnitary(_ m: Matrix, _ ct: Matrix) -> Bool {
    let mct = mmul(m, ct)
    let ctm = mmul(ct, m)
    return isEqual([mct, ctm, mi(mct.count)])
}

func yn(_ b: Bool) -> String { return b ? "True" : "False" }

func printm(_ comment: String, _ m: Matrix) {
    print(comment)
    let fields = m.map { row in row.map { fmtG($0.re, false) + fmtG($0.im, true) + "j" } }
    let width = fields.flatMap { $0 }.map { $0.count }.max()!
    for row in fields {
        print(row.map { String(repeating: " ", count: width - $0.count) + $0 }.joined(separator: ", "))
    }
}

let x = 2.0.squareRoot() / 2.0
let matrices: [Matrix] = [
    [[Complex(re: 3, im: 0), Complex(re: 2, im: 1)],
     [Complex(re: 2, im: -1), Complex(re: 1, im: 0)]],
    [[Complex(re: 1, im: 0), Complex(re: 1, im: 0), Complex(re: 0, im: 0)],
     [Complex(re: 0, im: 0), Complex(re: 1, im: 0), Complex(re: 1, im: 0)],
     [Complex(re: 1, im: 0), Complex(re: 0, im: 0), Complex(re: 1, im: 0)]],
    [[Complex(re: x, im: 0), Complex(re: x, im: 0), Complex(re: 0, im: 0)],
     [Complex(re: 0, im: -x), Complex(re: 0, im: x), Complex(re: 0, im: 0)],
     [Complex(re: 0, im: 0), Complex(re: 0, im: 0), Complex(re: 0, im: 1)]],
]

for matrix in matrices {
    print("")
    printm("Matrix:", matrix)
    let ct = conjugateTranspose(matrix)
    printm("Its conjugate transpose:", ct)
    print("Hermitian? \(yn(isHermitian(matrix, ct))).")
    print("Normal?    \(yn(isNormal(matrix, ct))).")
    print("Unitary?   \(yn(isUnitary(matrix, ct))).")
}
