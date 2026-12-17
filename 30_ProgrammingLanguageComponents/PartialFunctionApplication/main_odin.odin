// Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Func :: proc(a: int) -> int

// A partially applied fs: f is bound, the sequence is still to come.
Fs_Partial :: struct {
	f: Func,
}

partial :: proc(g: Func) -> Fs_Partial {
	return Fs_Partial{f = g}
}

fs :: proc(f: Func, x: []int, out: []int) {
	for a, i in x {
		out[i] = f(a)
	}
}

call :: proc(p: Fs_Partial, x: []int, out: []int) {
	fs(p.f, x, out)
}

f1 :: proc(a: int) -> int { return a * 2 }
f2 :: proc(a: int) -> int { return a * a }

show :: proc(a: []int) {
	fmt.print("[")
	for v, i in a {
		if i > 0 {
			fmt.print(", ")
		}
		fmt.print(v)
	}
	fmt.println("]")
}

main :: proc() {
	fsf1 := partial(f1)
	fsf2 := partial(f2)
	s := [4]int{1, 2, 3, 4}
	r: [4]int
	call(fsf1, s[:], r[:])
	show(r[:])
	call(fsf2, s[:], r[:])
	show(r[:])
}
