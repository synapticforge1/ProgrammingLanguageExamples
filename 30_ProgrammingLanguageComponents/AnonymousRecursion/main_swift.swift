// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Updated for current Swift; the RC code's fib(0) is 1 and it asserts on negatives, this one returns nil.
func fib(_ n: Int) -> Int? {
    if n < 0 { return nil }
    let f: (Int) -> Int = {
        func f(_ n: Int) -> Int {
            return n < 2 ? n : f(n - 1) + f(n - 2)
        }
        return f
    }()
    return f(n)
}

for n in [-1, 0, 1, 2, 3, 4, 5, 10] {
    if let r = fib(n) {
        print("Fib(\(n)) = \(r)")
    } else {
        print("Fib(\(n)) = None")
    }
}
