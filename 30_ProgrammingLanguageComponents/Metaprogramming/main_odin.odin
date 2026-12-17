// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin has no preprocessor and no macros. Its compile-time facilities are parametric polymorphism ($T), `when`
// (compile-time if), `#unroll` and run-time type information.
package main

import "core:fmt"

min_of :: proc(x, y: $T) -> T {
	return x if x < y else y
}

describe :: proc($T: typeid) -> string {
	when T == f64 || T == f32 {
		return "floating point"
	} else {
		return "not floating point"
	}
}

main :: proc() {
	fmt.println(min_of(1, 2), min_of(3.5, 2.5))
	fmt.println("f64:", describe(f64), "int:", describe(int))
	#unroll for i in 0 ..< 3 {
		fmt.println("unrolled at compile time:", i)
	}
	fmt.println(type_info_of(int), type_info_of(f64))
}
