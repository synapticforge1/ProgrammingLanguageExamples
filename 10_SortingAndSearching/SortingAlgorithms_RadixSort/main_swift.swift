// Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
// Written for this collection from the task description (Rosetta Code has no Swift solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
// LSD radix sort (base 10); values are offset by the minimum so negatives work.
func radixSort(_ a: inout [Int]) {
    let mn = a.min()!
    let mx = a.max()!
    var e = 1
    while (mx - mn) / e > 0 {
        var cnt = [Int](repeating: 0, count: 10)
        for x in a { cnt[((x - mn) / e) % 10] += 1 }
        for d in 1..<10 { cnt[d] += cnt[d - 1] }
        var b = [Int](repeating: 0, count: a.count)
        for i in stride(from: a.count - 1, through: 0, by: -1) {
            let d = ((a[i] - mn) / e) % 10
            cnt[d] -= 1
            b[cnt[d]] = a[i]
        }
        a = b
        e *= 10
    }
}

var a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print(a.map(String.init).joined(separator: " "))
radixSort(&a)
print(a.map(String.init).joined(separator: " "))
