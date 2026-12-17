// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for Swift 6 syntax and the shared output format. See ATTRIBUTION.md.
struct RecursiveFunc<F> {
  let o : (RecursiveFunc<F>) -> F
}

func Y<A, B>(_ f: @escaping (@escaping (A) -> B) -> (A) -> B) -> (A) -> B {
  let r = RecursiveFunc<(A) -> B> { w in f { w.o(w)($0) } }
  return r.o(r)
}

let fac = Y { (f: @escaping (Int) -> Int) in
  { $0 <= 1 ? 1 : $0 * f($0-1) }
}
let fib = Y { (f: @escaping (Int) -> Int) in
  { $0 <= 2 ? 1 : f($0-1)+f($0-2) }
}
print("Factorial(1..10)   : " + (1...10).map { String(fac($0)) }.joined(separator: "  "))
print("Fibonacci(1..10)   : " + (1...10).map { String(fib($0)) }.joined(separator: "  "))
