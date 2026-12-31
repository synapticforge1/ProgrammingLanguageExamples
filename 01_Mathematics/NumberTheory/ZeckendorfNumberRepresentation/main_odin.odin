// Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	fmt.print("Fibonacci digit multipliers: [")
	print_multipliers(1, 1, 20)
	fmt.println("]")
	for i in 0 ..= 20 {
		digits := fmt.tprintf("%b", zeckendorf(i))
		fmt.printfln("%3d: %8s", i, digits)
	}
}

// Prints the sequence {1, 2, 3,..} from its first member >= n down to 1:
// construct sequence on the way in, print it on the way out.
print_multipliers :: proc(fib0, fib1, n: int) {
	if fib1 < n {
		print_multipliers(fib1, fib0 + fib1, n)
		fmt.print(", ")
	}
	fmt.print(fib1)
}

zeckendorf :: proc(n: int) -> int {
	// initial arguments of fib0 = 1 and fib1 = 1 will produce
	// the Fibonacci sequence {1, 2, 3,..} on the stack as successive
	// values of fib1.
	_, set := zr(1, 1, n, 0)
	return set
}

zr :: proc(fib0, fib1, n: int, bit: uint) -> (remaining, set: int) {
	if fib1 > n {
		return n, 0
	}
	// recurse.
	// construct sequence on the way in, construct ZR on the way out.
	remaining, set = zr(fib1, fib0 + fib1, n, bit + 1)
	if fib1 <= remaining {
		set |= 1 << bit
		remaining -= fib1
	}
	return
}
