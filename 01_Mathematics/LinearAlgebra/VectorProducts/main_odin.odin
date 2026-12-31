// Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Vec :: [3]int

crossp :: proc(a, b: Vec) -> Vec {
	return Vec{a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]}
}

dotp :: proc(a, b: Vec) -> int {
	sum := 0
	for i in 0 ..< 3 {
		sum += a[i] * b[i]
	}
	return sum
}

scalartriplep :: proc(a, b, c: Vec) -> int {
	return dotp(a, crossp(b, c))
}

vectortriplep :: proc(a, b, c: Vec) -> Vec {
	return crossp(a, crossp(b, c))
}

show :: proc(v: Vec) {
	fmt.printf("(%d, %d, %d)", v[0], v[1], v[2])
}

main :: proc() {
	a := Vec{3, 4, 5}
	b := Vec{4, 3, 5}
	c := Vec{-5, -12, -13}

	fmt.printf("a = ")
	show(a)
	fmt.printf(";  b = ")
	show(b)
	fmt.printf(";  c = ")
	show(c)
	fmt.println()
	fmt.printfln("a . b = %d", dotp(a, b))
	fmt.printf("a x b = ")
	show(crossp(a, b))
	fmt.println()
	fmt.printfln("a . (b x c) = %d", scalartriplep(a, b, c))
	fmt.printf("a x (b x c) = ")
	show(vectortriplep(a, b, c))
	fmt.println()
}
