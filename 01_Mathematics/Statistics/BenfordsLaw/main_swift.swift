// Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for Swift 6 (String.characters is gone). See ATTRIBUTION.md.
// The Rosetta Code program reads the numbers from a file; here fibonacciLines() computes them exactly, in limbs of 18 decimal digits.
import Foundation

/* Returns the first n Fibonacci numbers, one decimal text per line */
func fibonacciLines(count n: Int) -> [String] {
    let base: UInt64 = 1_000_000_000_000_000_000
    // lowest limb first
    var a: [UInt64] = [1]
    var b: [UInt64] = [1]
    var lines: [String] = []

    for _ in 0..<n {
        var line = String(a[a.count - 1])
        for limb in a.dropLast().reversed() {
            let digits = String(limb)
            line += String(repeating: "0", count: 18 - digits.count) + digits
        }
        lines.append(line)

        var sum: [UInt64] = []
        var carry: UInt64 = 0
        for i in 0..<b.count {
            let s = b[i] + (i < a.count ? a[i] : 0) + carry
            sum.append(s % base)
            carry = s / base
        }
        if carry > 0 {
            sum.append(carry)
        }
        (a, b) = (b, sum)
    }
    return lines
}

/* Calculates the probability following Benford's law */
func benford(digit z: Int) -> Double {
    if z <= 0 || z > 9 {
        perror("Argument must be between 1 and 9.")
        return 0
    }

    return log10(Double(1) + Double(1) / Double(z))
}

let lines = fibonacciLines(count: 1000)

var digitCount: UInt64 = 0
var countDigit: [UInt64] = [0, 0, 0, 0, 0, 0, 0, 0, 0]

// check digits line by line
for line in lines {
    if line == "" {
        continue
    }
    let charLine = Array(line)
    switch charLine[0] {
    case "1":
        countDigit[0] += 1
        digitCount += 1
    case "2":
        countDigit[1] += 1
        digitCount += 1
    case "3":
        countDigit[2] += 1
        digitCount += 1
    case "4":
        countDigit[3] += 1
        digitCount += 1
    case "5":
        countDigit[4] += 1
        digitCount += 1
    case "6":
        countDigit[5] += 1
        digitCount += 1
    case "7":
        countDigit[6] += 1
        digitCount += 1
    case "8":
        countDigit[7] += 1
        digitCount += 1
    case "9":
        countDigit[8] += 1
        digitCount += 1
    default:
        break
    }
}

func pad(_ s: String) -> String {
    return s + String(repeating: " ", count: 12 - s.count)
}

// print result
print(pad("digit") + pad("actual") + pad("expected"))
for i in 0..<9 {
    let temp: Double = Double(countDigit[i]) / Double(digitCount)
    let ben = benford(digit: i + 1)
    print(pad(String(i + 1)) + pad(String(format: "%.6f", temp)) + pad(String(format: "%.6f", ben)))
}
