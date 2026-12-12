// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

print_list :: proc(label: string, a: []int) {
	fmt.print(label, "[", sep = "")
	for v, i in a {
		if i > 0 {
			fmt.print(", ")
		}
		fmt.print(v)
	}
	fmt.println("]")
}

show :: proc(tower: []int) {
	n := len(tower)
	hl := make([]int, n)
	hr := make([]int, n)
	wl := make([]int, n)
	defer delete(hl)
	defer delete(hr)
	defer delete(wl)
	total := 0
	for i in 0 ..< n {
		for k in 0 ..< i {
			hl[i] = max(hl[i], tower[k])
		}
		for k in i + 1 ..< n {
			hr[i] = max(hr[i], tower[k])
		}
		wl[i] = max(min(hl[i], hr[i]) - tower[i], 0)
		total += wl[i]
	}
	print_list("highest_left:   ", hl)
	print_list("highest_right:  ", hr)
	print_list("water_level:    ", wl)
	print_list("tower_level:    ", tower)
	fmt.printfln("total_water:    %d\n", total)
}

main :: proc() {
	show([]int{1, 5, 3, 7, 2})
	show([]int{5, 3, 7, 2, 6, 4, 5, 9, 1, 2})
	show([]int{2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1})
	show([]int{5, 5, 5, 5})
	show([]int{5, 6, 7, 8})
	show([]int{8, 7, 7, 6})
	show([]int{6, 7, 10, 7, 6})
}
