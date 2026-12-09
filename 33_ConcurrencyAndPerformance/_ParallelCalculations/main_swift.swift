// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for the shared test data (Int arithmetic, no BigInt package, results stored by index). See ATTRIBUTION.md.
import Foundation

let numbers: [Int] = [
  112272537195293,
  112582718962171,
  112272537095293,
  115280098190773,
  115797840077099,
  1099726829285419,
]

func lowestFactor(_ n: Int, start: Int = 3) -> Int {
  if n % 2 == 0 { return 2 }
  let searchMax = Int(Double(n).squareRoot()) + 1
  var i = start
  while i < searchMax {
    if n % i == 0 { return i }
    i += 2
  }
  return n
}

func primeFactors(_ number: Int, _ first: Int) -> [Int] {
  var n = number
  var lowest = first
  var pf = [Int]()
  while n > 1 {
    pf.append(lowest)
    n /= lowest
    lowest = lowestFactor(n, start: max(lowest, 3))
  }
  return pf
}

// concurrentPerform runs the iterations on several threads; each writes only its own slot.
var lowest = [Int](repeating: 0, count: numbers.count)
lowest.withUnsafeMutableBufferPointer { buf in
  let slots = buf
  DispatchQueue.concurrentPerform(iterations: numbers.count) { i in
    slots[i] = lowestFactor(numbers[i])
  }
}

print("For these numbers:")
for n in numbers { print(n) }

var best = 0
for i in 1..<numbers.count {
  if lowest[i] > lowest[best] || (lowest[i] == lowest[best] && numbers[i] > numbers[best]) { best = i }
}
print("The one with the largest minimum prime factor is \(numbers[best]):")
let list = primeFactors(numbers[best], lowest[best]).map { String($0) }.joined(separator: ", ")
print("All its prime factors in order are: [\(list)]")
