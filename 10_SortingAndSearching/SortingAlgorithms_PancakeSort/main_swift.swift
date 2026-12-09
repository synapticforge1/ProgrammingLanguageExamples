// Rosetta Code: Sorting algorithms/Pancake sort - https://rosettacode.org/wiki/Sorting_algorithms/Pancake_sort
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), rewritten for Swift 6 (no inout-by-var parameters, n--, println or overlapping swap) and the shared test data. See ATTRIBUTION.md.
struct PancakeSort {
    var arr: [Int]

    mutating func flip(_ n: Int) {
        for i in 0 ..< (n + 1) / 2 {
            arr.swapAt(n - i, i)
        }
    }

    func minmax(_ n: Int) -> [Int] {
        var xm = arr[0]
        var xM = arr[0]
        var posm = 0
        var posM = 0

        for i in 1..<max(n, 1) {
            if arr[i] < xm {
                xm = arr[i]
                posm = i
            } else if arr[i] > xM {
                xM = arr[i]
                posM = i
            }
        }

        return [posm, posM]
    }

    mutating func sort(_ nIn: Int, dir dirIn: Int) {
        var n = nIn
        var dir = dirIn
        if n == 0 {
            return
        }

        let mM = minmax(n)
        let bestXPos = mM[dir]
        let altXPos = mM[1 - dir]
        var flipped = false

        if bestXPos == n - 1 {
            n -= 1
        } else if bestXPos == 0 {
            flip(n - 1)
            n -= 1
        } else if altXPos == n - 1 {
            dir = 1 - dir
            n -= 1
            flipped = true
        } else {
            flip(bestXPos)
        }

        sort(n, dir: dir)

        if flipped {
            flip(n)
        }
    }
}

let arr = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
print(arr.map { String($0) }.joined(separator: " "))
var a = PancakeSort(arr: arr)
a.sort(arr.count, dir: 1)
print(a.arr.map { String($0) }.joined(separator: " "))
