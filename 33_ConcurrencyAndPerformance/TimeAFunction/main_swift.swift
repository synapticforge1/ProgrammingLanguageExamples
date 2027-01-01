// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data (the functions of main_py.py instead of Ackermann; times go to stderr). See ATTRIBUTION.md.
// Changed (D102): the time is printed in the same form as in the other languages.
import Foundation

let reps = 10000

public struct TimeResult {
  public var seconds: Double
  public var nanoSeconds: Double

  public var duration: Double { seconds + (nanoSeconds / 1e9) }

  @usableFromInline
  init(seconds: Double, nanoSeconds: Double) {
    self.seconds = seconds
    self.nanoSeconds = nanoSeconds
  }
}

public struct ClockTimer {
  @inlinable @inline(__always)
  public static func time<T>(_ f: () throws -> T) rethrows -> (T, TimeResult) {
    var tsi = timespec()
    var tsf = timespec()

    clock_gettime(CLOCK_MONOTONIC_RAW, &tsi)
    let res = try f()
    clock_gettime(CLOCK_MONOTONIC_RAW, &tsf)

    let secondsElapsed = difftime(tsf.tv_sec, tsi.tv_sec)
    let nanoSecondsElapsed = Double(tsf.tv_nsec - tsi.tv_nsec)

    return (res, TimeResult(seconds: secondsElapsed, nanoSeconds: nanoSecondsElapsed))
  }
}

func nothing() {}

func identity(_ x: Int) -> Int { return x }

func qsort(_ l: [Int]) -> [Int] {
  if l.count <= 1 { return l }
  let lt = l.dropFirst().filter { $0 < l[0] }
  let ge = l.dropFirst().filter { $0 >= l[0] }
  return qsort(lt) + [l[0]] + qsort(ge)
}

var sink = 0

// microseconds per call of f (the results are summed in sink so the calls are not removed)
func report(_ label: String, _ f: () -> Int) {
  let (total, t) = ClockTimer.time { () -> Int in
    var sum = 0
    for _ in 0..<reps { sum &+= f() }
    return sum
  }
  sink &+= total
  let micros = String(format: "%.4f", t.duration * 1e6 / Double(reps))
  FileHandle.standardError.write("\(label) takes \(micros) microseconds per call\n".data(using: .utf8)!)
}

print("nothing() -> none")
report("nothing()") { nothing(); return 0 }
print("identity(1) -> \(identity(1))")
report("identity(1)") { identity(1) }
print("pow(2, 30) -> \(Int(pow(2.0, 30.0)))")
report("pow(2, 30)") { Int(pow(2.0, 30.0)) }
for n in 0..<10 {
  print("qsort(range(\(n))) -> \(qsort(Array(0..<n)))")
  report("qsort(range(\(n)))") { qsort(Array(0..<n)).count }
}
