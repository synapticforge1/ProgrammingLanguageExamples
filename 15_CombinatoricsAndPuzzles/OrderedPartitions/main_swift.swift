// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Transliterated from main_kt.kt (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func nextPerm(_ perm: inout [Int]) -> Bool {
    let size = perm.count
    var k = -1
    var i = size - 2
    while i >= 0 {
        if perm[i] < perm[i + 1] {
            k = i
            break
        }
        i -= 1
    }
    if k == -1 { return false }  // last permutation
    var l = size - 1
    while l >= k {
        if perm[k] < perm[l] {
            perm.swapAt(k, l)
            var m = k + 1
            var n = size - 1
            while m < n {
                perm.swapAt(m, n)
                m += 1
                n -= 1
            }
            break
        }
        l -= 1
    }
    return true
}

func isMonotonic(_ list: ArraySlice<Int>) -> Bool {
    var prev = list.first ?? 0
    for v in list.dropFirst() {
        if v < prev { return false }
        prev = v
    }
    return true
}

func show(_ a: [Int]) -> String {
    "[" + a.map { String($0) }.joined(separator: ", ") + "]"
}

func partitions(_ sizes: [Int]) {
    print("\npartitions(\(show(sizes))) -> \n")
    let totalSize = sizes.reduce(0, +)
    var perm = Array(1...max(totalSize, 1)).prefix(totalSize).map { $0 }

    repeat {
        var partition: [String] = []
        var sum = 0
        var isValid = true
        for size in sizes {
            let sl = perm[sum..<(sum + size)]
            if !isMonotonic(sl) {
                isValid = false
                break
            }
            partition.append(show(Array(sl)))
            sum += size
        }
        if isValid { print("    [" + partition.joined(separator: ", ") + "]") }
    } while nextPerm(&perm)
}

print("Tests of the partitions function:")
partitions([2, 0, 2])
partitions([1, 1, 1])
