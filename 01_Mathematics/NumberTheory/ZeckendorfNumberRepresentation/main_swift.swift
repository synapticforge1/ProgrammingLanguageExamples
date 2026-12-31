// Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Fib: Sequence, IteratorProtocol {
    var memo = [1, 2]
    mutating func next() -> Int? {
        memo.append(memo.reduce(0, +))
        return memo.removeFirst()
    }
}

func sequenceDownFromN(_ n: Int) -> [Int] {
    var seq: [Int] = []
    for s in Fib() {
        seq.append(s)
        if s >= n { break }
    }
    return seq.reversed()
}

func zeckendorf(_ n: Int) -> [Int] {
    if n == 0 { return [0] }
    let seq = sequenceDownFromN(n)
    var digits: [Int] = []
    var nleft = n
    for s in seq {
        if s <= nleft {
            digits.append(1)
            nleft -= s
        } else {
            digits.append(0)
        }
    }
    precondition(nleft == 0, "Check all of n is accounted for")
    precondition(zip(digits, seq).map { $0 * $1 }.reduce(0, +) == n, "Assert digits are correct")
    while digits[0] == 0 {
        // Remove any zeroes padding L.H.S.
        digits.removeFirst()
    }
    return digits
}

func pad(_ s: String, _ width: Int) -> String {
    String(repeating: " ", count: max(0, width - s.count)) + s
}

let n = 20
print("Fibonacci digit multipliers: \(sequenceDownFromN(n))")
for i in 0...n {
    print("\(pad(String(i), 3)): \(pad(zeckendorf(i).map(String.init).joined(), 8))")
}
