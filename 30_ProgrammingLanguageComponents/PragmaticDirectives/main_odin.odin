// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Transliterated from main_rs.rs (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Padded :: struct {
	c: u8,
	i: u32,
}

Packed :: struct #packed {
	c: u8,
	i: u32,
}

#assert(size_of(Packed) == 5, "#packed removes the padding")

@(private = "file")
hidden :: proc() -> int {
	return 7
}

@(require_results)
add :: proc(a, b: int) -> int {
	return a + b
}

@(deprecated = "use add")
old_add :: proc(a, b: int) -> int {
	return a + b
}

sum_unchecked :: proc(xs: []int) -> int {
	#no_bounds_check {
		total := 0
		for i in 0 ..< len(xs) {
			total += xs[i]
		}
		return total
	}
}

main :: proc() {
	fmt.println("size_of(Padded) =", size_of(Padded))
	fmt.println("#packed size_of(Packed) =", size_of(Packed))
	fmt.println("#assert(size_of(Packed) == 5) passed at compile time")
	fmt.println("@(private = \"file\") hidden() =", hidden())
	fmt.println("@(require_results) add(2, 3) =", add(2, 3))
	fmt.println("@(deprecated) old_add(2, 3) =", old_add(2, 3))
	fmt.println("#no_bounds_check sum_unchecked =", sum_unchecked([]int{1, 2, 3, 4}))
	when ODIN_OS == .Windows || ODIN_OS == .Linux || ODIN_OS == .Darwin {
		fmt.println("when (compile-time if): the branch for a desktop OS was compiled")
	} else {
		fmt.println("when (compile-time if): other OS")
	}
}
