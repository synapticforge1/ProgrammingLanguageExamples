// Rosetta Code: Vogel's approximation method - https://rosettacode.org/wiki/Vogel's_approximation_method
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
var supply = [50, 60, 50, 50]
var demand = [30, 20, 70, 30, 60]

let costs = [
    [16, 16, 13, 22, 17],
    [14, 14, 13, 19, 15],
    [19, 19, 20, 23, 50],
    [50, 12, 50, 15, 11],
]

let nRows = supply.count
let nCols = demand.count

var rowDone = [Bool](repeating: false, count: nRows)
var colDone = [Bool](repeating: false, count: nCols)
var results = [[Int]](repeating: [Int](repeating: 0, count: nCols), count: nRows)

// penalty, lowest cost and position of the lowest cost for row or column j
func diff(_ j: Int, _ len: Int, _ isRow: Bool) -> [Int] {
    var min1 = Int(Int32.max), min2 = Int(Int32.max), minP = -1
    for i in 0..<len {
        if isRow ? colDone[i] : rowDone[i] { continue }
        let c = isRow ? costs[j][i] : costs[i][j]
        if c < min1 {
            min2 = min1
            min1 = c
            minP = i
        } else if c < min2 {
            min2 = c
        }
    }
    return [min2 - min1, min1, minP]
}

func maxPenalty(_ len1: Int, _ len2: Int, _ isRow: Bool) -> [Int] {
    var md = Int(Int32.min), pc = -1, pm = -1, mc = -1
    for i in 0..<len1 {
        if isRow ? rowDone[i] : colDone[i] { continue }
        let res = diff(i, len2, isRow)
        if res[0] > md {
            md = res[0]  // max diff
            pm = i       // pos of max diff
            mc = res[1]  // min cost
            pc = res[2]  // pos of min cost
        }
    }
    return isRow ? [pm, pc, mc, md] : [pc, pm, mc, md]
}

func nextCell() -> [Int] {
    let res1 = maxPenalty(nRows, nCols, true)
    let res2 = maxPenalty(nCols, nRows, false)
    if res1[3] == res2[3] { return res1[2] < res2[2] ? res1 : res2 }
    return res1[3] > res2[3] ? res2 : res1
}

var supplyLeft = supply.reduce(0, +)
var totalCost = 0
while supplyLeft > 0 {
    let cell = nextCell()
    let r = cell[0], c = cell[1]
    let q = min(demand[c], supply[r])
    demand[c] -= q
    if demand[c] == 0 { colDone[c] = true }
    supply[r] -= q
    if supply[r] == 0 { rowDone[r] = true }
    results[r][c] = q
    supplyLeft -= q
    totalCost += q * costs[r][c]
}

print("    A   B   C   D   E")
for i in 0..<nRows {
    var line = String(UnicodeScalar(UInt8(87 + i)))
    for item in results[i] {
        line += "  " + (item < 10 ? " " : "") + String(item)
    }
    print(line)
}
print("\nTotal Cost = \(totalCost)")
