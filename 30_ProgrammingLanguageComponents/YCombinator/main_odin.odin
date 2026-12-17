// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Transliterated from main_c.c (Rosetta Code has no Odin solution; Odin procedures cannot capture variables, so a function value carries a pointer to itself). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Func :: struct {
	fnp:  proc(f: ^Func, n: i64) -> i64,
	self: ^Func,
}

call :: proc(f: ^Func, n: i64) -> i64 {
	return f.fnp(f, n)
}

Y :: proc(g: ^Func, f: proc(f: ^Func, n: i64) -> i64) -> ^Func {
	g.fnp = f
	g.self = g
	return g
}

fac :: proc(self: ^Func, n: i64) -> i64 {
	if n > 1 {
		return n * call(self.self, n - 1)
	}
	return 1
}

fib :: proc(self: ^Func, n: i64) -> i64 {
	if n > 2 {
		return call(self.self, n - 1) + call(self.self, n - 2)
	}
	return 1
}

main :: proc() {
	slot: Func
	f := Y(&slot, fac)
	fmt.print("Factorial(1..10)   : ")
	for i: i64 = 1; i <= 10; i += 1 {
		if i > 1 {
			fmt.print("  ")
		}
		fmt.print(call(f, i))
	}
	f = Y(&slot, fib)
	fmt.print("\nFibonacci(1..10)   : ")
	for i: i64 = 1; i <= 10; i += 1 {
		if i > 1 {
			fmt.print("  ")
		}
		fmt.print(call(f, i))
	}
	fmt.println()
}
