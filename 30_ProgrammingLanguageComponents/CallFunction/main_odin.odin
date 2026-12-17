// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Transliterated from main_kt.kt (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin has default and named arguments and variadic parameters (..int) itself; it has no closures, so partial
// application is a struct that keeps the first argument.
package main

import "core:fmt"
import "core:math"

fun1 :: proc() {
	fmt.println("No arguments")
}

fun2 :: proc(i: int) {
	fmt.printfln("One argument = %d", i)
}

fun3 :: proc(i: int, j: int = 0) {
	fmt.printfln("One required argument = %d, one optional argument = %d", i, j)
}

fun4 :: proc(v: ..int) {
	fmt.printf("Variable number of arguments = [")
	for x, k in v {
		if k > 0 {
			fmt.printf(", ")
		}
		fmt.printf("%d", x)
	}
	fmt.println("]")
}

fun5 :: proc(i: int) -> int {
	return i * i
}

fun6 :: proc(i: int, f: proc(int) -> int) -> int {
	return f(i)
}

fun7 :: proc(i: int) -> f64 {
	return f64(i) / 2.0
}

Fun8 :: struct {
	x: string,
}

fun8_call :: proc(self: Fun8, y: string) -> string {
	return fmt.tprintf("%s %s", self.x, y)
}

main :: proc() {
	fun1() // no arguments
	fun2(2) // fixed number of arguments, one here
	fun3(3) // optional argument, default value used here
	fun4(4, 5, 6) // variable number of arguments
	fun3(j = 8, i = 7) // named arguments, order unimportant
	b := false
	if b {
		fun1()
	} else {
		fun2(9) // statement context
	}
	fmt.println(1 + fun6(4, fun5) + 3) // first class context within an expression
	fmt.println(fun5(5)) // obtaining return value
	fmt.println(int(math.round(2.6))) // built-in function
	fun1() // subroutine (no result)
	fmt.println(fun7(11))
	fmt.println(fun8_call(Fun8{x = "Hello"}, "world")) // partial application
}
