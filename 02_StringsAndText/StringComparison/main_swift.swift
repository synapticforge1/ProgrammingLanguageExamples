// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func show<T>(_ v: T) -> String {
    if let s = v as? String { return "'\(s)'" }
    return "\(v)"
}

func compare<T: Comparable>(_ a: T, _ b: T) {
    print("")
    if a < b { print("\(show(a)) is strictly less than \(show(b))") }
    if a <= b { print("\(show(a)) is less than or equal to \(show(b))") }
    if a > b { print("\(show(a)) is strictly greater than \(show(b))") }
    if a >= b { print("\(show(a)) is greater than or equal to \(show(b))") }
    if a == b { print("\(show(a)) is equal to \(show(b))") }
    if a != b { print("\(show(a)) is not equal to \(show(b))") }
}

compare("YUP", "YUP")
compare("BALL", "BELL")
compare("24", "123")
compare(24, 123)
compare(5, 5)
