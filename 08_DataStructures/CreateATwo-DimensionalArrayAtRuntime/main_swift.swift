// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
let w = 5  // width, read from standard input on the RC page
let h = 4  // height

var array = Array<[Int]>(repeating: Array<Int>(repeating: 0, count: w), count: h)

for i in 0..<h {
    for j in 0..<w {
        array[i][j] = 1 + i + j
    }
}

for row in array {
    print("[ " + row.map { String($0) }.joined(separator: ", ") + " ]")
}
