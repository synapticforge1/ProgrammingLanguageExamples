// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC solution shows call forms (external names, a default argument, variadic opts); the shared
// functions are defined here.
import Foundation

func fun1() { print("No arguments") }

func fun2(_ i: Int) { print("One argument = \(i)") }

func fun3(i: Int, j: Int = 0) { print("One required argument = \(i), one optional argument = \(j)") }

func fun4(_ v: Int...) { print("Variable number of arguments = \(v)") }

func fun5(_ i: Int) -> Int { return i * i }

func fun6(_ i: Int, _ f: (Int) -> Int) -> Int { return f(i) }

func fun7(_ i: Int) -> Double { return Double(i) / 2.0 }

func fun8(_ x: String) -> (String) -> String { return { y in x + " " + y } }

fun1()                   // no arguments
fun2(2)                  // fixed number of arguments, one here
fun3(i: 3)               // optional argument, default value used here
fun4(4, 5, 6)            // variable number of arguments
fun3(i: 7, j: 8)         // named arguments (Swift requires the declared order)
let b = false
if b { fun1() } else { fun2(9) }              // statement context
print(1 + fun6(4, fun5) + 3)                  // first class context within an expression
print(fun5(5))                                // obtaining return value
print(Int((2.6).rounded()))                   // built-in function
fun1()                   // subroutine (returns Void)
print(fun7(11))
print(fun8("Hello")("world"))                 // partial application by closure
