// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func beadSort(_ a: inout [Int]) {
    let n = a.count
    let mx = a.max()!
    var beads = [UInt8](repeating: 0, count: n * mx)
    for i in 0..<n {
        for j in 0..<a[i] { beads[i * mx + j] = 1 }
    }
    for j in 0..<mx {
        var sum = 0
        for i in 0..<n {
            sum += Int(beads[i * mx + j])
            beads[i * mx + j] = 0
        }
        for i in (n - sum)..<n { beads[i * mx + j] = 1 }
    }
    for i in 0..<n {
        var j = 0
        while j < mx && beads[i * mx + j] == 1 { j += 1 }
        a[i] = j
    }
}

func show(_ a: [Int]) {
    print(a.map { String($0) }.joined(separator: " "))
}

var x = [5, 3, 1, 7, 4, 1, 1, 20]
show(x)
beadSort(&x)
show(x)
