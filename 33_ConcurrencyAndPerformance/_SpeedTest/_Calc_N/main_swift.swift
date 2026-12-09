// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_rs.rs.
import Dispatch
import Foundation

func partial(_ n: Int, _ a1: Int) -> Int {
    var acc = 0
    let r1 = n - a1
    var a2 = a1
    while a2 <= r1 / 7 {
        let r2 = r1 - a2
        let x2 = a1 ^ a2
        var a3 = a2
        while a3 <= r2 / 6 {
            let r3 = r2 - a3
            let x3 = x2 ^ a3
            var a4 = a3
            while a4 <= r3 / 5 {
                let r4 = r3 - a4
                let x4 = x3 ^ a4
                var a5 = a4
                while a5 <= r4 / 4 {
                    let r5 = r4 - a5
                    let x5 = x4 ^ a5
                    var a6 = a5
                    while a6 <= r5 / 3 {
                        let r6 = r5 - a6
                        let x6 = x5 ^ a6
                        var a7 = a6
                        while a7 <= r6 / 2 {
                            acc &+= x6 ^ a7 ^ (r6 - a7)
                            a7 += 1
                        }
                        a6 += 1
                    }
                    a5 += 1
                }
                a4 += 1
            }
            a3 += 1
        }
        a2 += 1
    }
    return acc
}

func calcN(_ n: Int) {
    let t1 = DispatchTime.now().uptimeNanoseconds
    let maxA1 = n / 8
    let cores = ProcessInfo.processInfo.activeProcessorCount
    let lock = NSLock()
    var total = 0
    // One worker per core; worker k takes a1 = 1 + k, 1 + k + cores, ...
    DispatchQueue.concurrentPerform(iterations: cores) { k in
        var sum = 0
        var a1 = 1 + k
        while a1 <= maxA1 {
            sum &+= partial(n, a1)
            a1 += cores
        }
        lock.lock()
        total += sum
        lock.unlock()
    }
    print("n = \(n), ans = \(total)")
    let secs = Double(DispatchTime.now().uptimeNanoseconds - t1) / 1e9
    FileHandle.standardError.write("n = \(n), cost = \(String(format: "%.6f", secs))s\n".data(using: .utf8)!)
}

for n in [100, 160, 300, 400, 500, 600] {
    calcN(n)
}
