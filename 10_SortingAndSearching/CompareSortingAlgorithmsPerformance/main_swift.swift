// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Transliterated from main_java.java (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

func bubbleSort(_ a: inout [Int]) {
    var n = a.count
    while n != 0 {
        var n2 = 0
        var i = 1
        while i < n {
            if a[i - 1] > a[i] {
                a.swapAt(i, i - 1)
                n2 = i
            }
            i += 1
        }
        n = n2
    }
}

func insertionSort(_ a: inout [Int]) {
    var index = 1
    while index < a.count {
        let value = a[index]
        var sub = index - 1
        while sub >= 0 && a[sub] > value {
            a[sub + 1] = a[sub]
            sub -= 1
        }
        a[sub + 1] = value
        index += 1
    }
}

func quickRec(_ a: inout [Int], _ first: Int, _ last: Int) {
    if last - first < 1 { return }
    let pivot = a[first + (last - first) / 2]
    var left = first, right = last
    while left <= right {
        while a[left] < pivot { left += 1 }
        while a[right] > pivot { right -= 1 }
        if left <= right {
            a.swapAt(left, right)
            left += 1
            right -= 1
        }
    }
    if first < right { quickRec(&a, first, right) }
    if left < last { quickRec(&a, left, last) }
}

func quickSort(_ a: inout [Int]) { quickRec(&a, 0, a.count - 1) }

func radixSort(_ a: inout [Int]) {
    let maxValue = a.max()!
    var exponent = 1
    while maxValue / exponent > 0 {
        var output = [Int](repeating: 0, count: a.count)
        var count = [Int](repeating: 0, count: 10)
        for v in a { count[(v / exponent) % 10] += 1 }
        for i in 1...9 { count[i] += count[i - 1] }
        for i in stride(from: a.count - 1, through: 0, by: -1) {
            let t = (a[i] / exponent) % 10
            output[count[t] - 1] = a[i]
            count[t] -= 1
        }
        a = output
        exponent *= 10
    }
}

func shellSort(_ a: inout [Int]) {
    for gap in [701, 301, 132, 57, 23, 10, 4, 1] { // Marcin Ciura's gap sequence
        var i = gap
        while i < a.count {
            let temp = a[i]
            var j = i
            while j >= gap && a[j - gap] > temp {
                a[j] = a[j - gap]
                j -= gap
            }
            a[j] = temp
            i += 1
        }
    }
}

func ones(_ n: Int) -> [Int] { [Int](repeating: 1, count: n) }
func ascending(_ n: Int) -> [Int] { Array(1...n) }

// Fixed-seed LCG so every language produces the same sequence
func random(_ n: Int) -> [Int] {
    var state: UInt32 = 12345
    var r: [Int] = []
    for _ in 0..<n {
        state = (state &* 1103515245 &+ 12345) & 0x7fffffff
        r.append(1 + Int((state >> 8) % UInt32(10 * n)))
    }
    return r
}

let sorts: [(String, (inout [Int]) -> Void)] = [
    ("Bubble", bubbleSort), ("Insert", insertionSort), ("Quick", quickSort), ("Radix", radixSort), ("Shell", shellSort),
]
let sequences: [(String, (Int) -> [Int])] = [("All Ones", ones), ("Ascending", ascending), ("Random", random)]

for n in [1, 10, 100, 300] {
    for (seqTitle, make) in sequences {
        for (sortTitle, sort) in sorts {
            var a = make(n)
            let start = DispatchTime.now().uptimeNanoseconds
            sort(&a)
            let micros = (DispatchTime.now().uptimeNanoseconds - start) / 1000
            var ok = true
            var sum = 0
            for i in 0..<a.count {
                if i > 0 && a[i - 1] > a[i] { ok = false }
                sum += a[i]
            }
            print("\(seqTitle) \(sortTitle) n=\(n) sorted=\(ok) sum=\(sum)")
            FileHandle.standardError.write("time \(seqTitle) \(sortTitle) n=\(n): \(micros) us\n".data(using: .utf8)!)
        }
    }
}
