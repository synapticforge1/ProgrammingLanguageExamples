// Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
// Written for this collection from the task description (Rosetta Code has no Swift solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
// merge two sorted arrays
func strandSortRange(_ x: [Int], _ y: [Int]) -> [Int] {
    var out: [Int] = []
    var i = 0, j = 0
    while i < x.count && j < y.count {
        if x[i] <= y[j] { out.append(x[i]); i += 1 } else { out.append(y[j]); j += 1 }
    }
    out += x[i...]
    out += y[j...]
    return out
}

// repeatedly pull an ascending strand out of the input and merge it into the result
func strandSort(_ a: inout [Int]) {
    var rem = a
    var res: [Int] = []
    while !rem.isEmpty {
        var sub = [rem[0]]
        var keep: [Int] = []
        for x in rem.dropFirst() {
            if x >= sub.last! { sub.append(x) } else { keep.append(x) }
        }
        rem = keep
        res = strandSortRange(res, sub)
    }
    a = res
}

var a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print(a.map(String.init).joined(separator: " "))
strandSort(&a)
print(a.map(String.init).joined(separator: " "))
