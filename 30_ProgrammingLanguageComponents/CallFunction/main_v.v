// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC solution is its own demo of V call forms; this one defines the shared functions and calls them
// the same way (options struct for optional and named arguments, ...int for variadic, a closure for partial application).
import math

fn fun1() {
	println('No arguments')
}

fn fun2(i int) {
	println('One argument = ${i}')
}

@[params]
struct F3 {
	i int
	j int
}

fn fun3(o F3) {
	println('One required argument = ${o.i}, one optional argument = ${o.j}')
}

fn fun4(v ...int) {
	println('Variable number of arguments = ${v}')
}

fn fun5(i int) int {
	return i * i
}

fn fun6(i int, f fn (int) int) int {
	return f(i)
}

fn fun7(i int) f64 {
	return f64(i) / 2.0
}

fn fun8(x string) fn (string) string {
	return fn [x] (y string) string {
		return x + ' ' + y
	}
}

fn main() {
	fun1() // no arguments
	fun2(2) // fixed number of arguments, one here
	fun3(i: 3) // optional argument, default value used here
	fun4(4, 5, 6) // variable number of arguments
	fun3(j: 8, i: 7) // named arguments (struct fields), order unimportant
	b := false
	if b {
		fun1()
	} else {
		fun2(9) // statement context
	}
	println(1 + fun6(4, fun5) + 3) // first class context within an expression
	println(fun5(5)) // obtaining return value
	println(int(math.round(2.6))) // built-in function
	fun1() // subroutine (no result)
	println(fun7(11))
	println(fun8('Hello')('world')) // partial application by closure
}
