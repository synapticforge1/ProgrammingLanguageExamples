// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

Set :: []int

write_set :: proc(sb: ^strings.Builder, s: Set) {
	strings.write_byte(sb, '[')
	for e, i in s {
		if i > 0 do strings.write_string(sb, ", ")
		fmt.sbprintf(sb, "%d", e)
	}
	strings.write_byte(sb, ']')
}

sets_string :: proc(ss: [dynamic]Set) -> string {
	sb := strings.builder_make()
	strings.write_byte(&sb, '[')
	for s, i in ss {
		if i > 0 do strings.write_string(&sb, ", ")
		write_set(&sb, s)
	}
	strings.write_byte(&sb, ']')
	return strings.to_string(sb)
}

power_set :: proc(s: Set) -> [dynamic]Set {
	r: [dynamic]Set
	append(&r, Set{})
	for es in s {
		fmt.printf("r: %-55s e: %d\n", sets_string(r), es)
		n := len(r)
		for i in 0 ..< n {
			u := make([]int, len(r[i]) + 1)
			copy(u, r[i])
			u[len(r[i])] = es
			append(&r, u)
		}
	}
	return r
}

main :: proc() {
	s := Set{0, 1, 2, 3}
	ps := power_set(s)
	sb := strings.builder_make()
	write_set(&sb, s)
	fmt.printf("\npowersetlist(%s) =\n  %s\n", strings.to_string(sb), sets_string(ps))
}
