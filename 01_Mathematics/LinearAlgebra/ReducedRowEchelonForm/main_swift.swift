// Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data and output format (the RC fragment is wrapped in a function on a [[Double]] matrix; one "[a, b, c, d]" line per row with %.1f like main_py.py). See ATTRIBUTION.md.
import Foundation

func rref(_ m: inout [[Double]]) {
    let rows = m.count
    let cols = m[0].count
    var lead = 0
        for r in 0..<rows {
            if (cols <= lead) { break }
            var i = r
            while (m[i][lead] == 0) {
                i += 1
                if (i == rows) {
                    i = r
                    lead += 1
                    if (cols == lead) {
                        lead -= 1
                        break
                    }
                }
            }
            for j in 0..<cols {
                let temp = m[r][j]
                m[r][j] = m[i][j]
                m[i][j] = temp
            }
            let div = m[r][lead]
            if (div != 0) {
                for j in 0..<cols {
                    m[r][j] /= div
                }
            }
            for j in 0..<rows {
                if (j != r) {
                    let sub = m[j][lead]
                    for k in 0..<cols {
                        m[j][k] -= (sub * m[r][k])
                    }
                }
            }
            lead += 1
        }
}

var m: [[Double]] = [
    [1, 2, -1, -4],
    [2, 3, -1, -11],
    [-2, 0, -3, 22],
]
rref(&m)
for row in m {
    print("[" + row.map { String(format: "%.1f", $0) }.joined(separator: ", ") + "]")
}
