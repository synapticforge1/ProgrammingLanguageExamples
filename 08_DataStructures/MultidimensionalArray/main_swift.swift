// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A 2-D array kept in one flat array; `fortran` selects column-major (order='F') storage.
struct Matrix {
    let data: [Int]
    let rows: Int
    let cols: Int
    let fortran: Bool

    func get(_ i: Int, _ j: Int) -> Int {
        return data[fortran ? j * rows + i : i * cols + j]
    }
}

func formatVec(_ v: [Int]) -> String {
    return "[" + v.map { String($0) }.joined(separator: " ") + "]"
}

func printMatrix(_ name: String, _ m: Matrix) {
    print("\(name):")
    for i in 0..<m.rows {
        let row = (0..<m.cols).map { j in m.get(i, j) }
        print((i == 0 ? "[" : " ") + formatVec(row) + (i == m.rows - 1 ? "]" : ""))
    }
    print("")
}

// a.reshape(-1): row by row (C order)
func reshape(_ m: Matrix) -> [Int] {
    var out: [Int] = []
    for i in 0..<m.rows {
        for j in 0..<m.cols { out.append(m.get(i, j)) }
    }
    return out
}

// a.reshape(-1, order='F'): column by column
func reshapeOrderF(_ m: Matrix) -> [Int] {
    var out: [Int] = []
    for j in 0..<m.cols {
        for i in 0..<m.rows { out.append(m.get(i, j)) }
    }
    return out
}

let a = Matrix(data: [1, 2, 3, 4], rows: 2, cols: 2, fortran: false) // stored 1 2 3 4, row-major
let b = Matrix(data: [1, 3, 2, 4], rows: 2, cols: 2, fortran: true) // same values, stored column-major

printMatrix("a", a)
printMatrix("b", b)
print("reshaped a:\n\(formatVec(reshape(a)))\n")
print("reshaped b:\n\(formatVec(reshape(b)))\n")
print("reshaped b order a:\n\(formatVec(reshapeOrderF(b)))")
