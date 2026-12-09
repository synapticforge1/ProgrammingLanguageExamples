// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func sortArray(_ a: inout [Int]) {
    let lo = a.min()!
    let hi = a.max()!
    var count = [Int](repeating: 0, count: hi - lo + 1)
    for v in a { count[v - lo] += 1 }
    var z = 0
    for v in lo...hi {
        for _ in 0..<count[v - lo] {
            a[z] = v
            z += 1
        }
    }
}

func show(_ a: [Int]) {
    print(a.map { String($0) }.joined(separator: " "))
}

var a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
show(a)
sortArray(&a)
show(a)
