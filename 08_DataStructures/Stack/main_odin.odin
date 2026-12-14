// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Stack :: struct {
	items: [dynamic]int,
}

push :: proc(k: ^Stack, s: int) {
	append(&k.items, s)
}

pop_top :: proc(k: ^Stack) -> (s: int, ok: bool) {
	if empty(k) {
		return
	}
	return pop(&k.items), true
}

peek :: proc(k: ^Stack) -> (s: int, ok: bool) {
	if empty(k) {
		return
	}
	return k.items[len(k.items) - 1], true
}

empty :: proc(k: ^Stack) -> bool {
	return len(k.items) == 0
}

main :: proc() {
	s: Stack
	defer delete(s.items)
	fmt.println("empty:", empty(&s))
	for i in 1 ..= 3 {
		push(&s, i)
		fmt.println("push", i)
	}
	fmt.println("empty:", empty(&s))
	for !empty(&s) {
		v, _ := pop_top(&s)
		fmt.println("pop", v)
	}
	fmt.println("empty:", empty(&s))
}
