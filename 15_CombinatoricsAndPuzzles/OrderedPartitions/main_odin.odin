// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Transliterated from main_rs.rs (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

WIDTH :: 8

sizes: [3]int
nb: int
blocks: [24]int

show_partition :: proc() {
	fmt.print("    [")
	for i in 0 ..< nb {
		if i > 0 {
			fmt.print(", ")
		}
		fmt.print("[")
		for j in 0 ..< sizes[i] {
			if j > 0 {
				fmt.print(", ")
			}
			fmt.print(blocks[i * WIDTH + j])
		}
		fmt.print("]")
	}
	fmt.println("]")
}

// choose sizes[b] of the unused numbers (taking the first one before skipping it), then go on with the next block
pick :: proc(rest: [8]int, n, b, i, k: int, mask: u32) {
	if k == 0 {
		next: [8]int
		nn := 0
		c := 0
		for t in 0 ..< n {
			if (mask & (u32(1) << u32(t))) != 0 {
				blocks[b * WIDTH + c] = rest[t]
				c += 1
			} else {
				next[nn] = rest[t]
				nn += 1
			}
		}
		go(next, nn, b + 1)
		return
	}
	if n - i < k {
		return
	}
	pick(rest, n, b, i + 1, k - 1, mask | (u32(1) << u32(i)))
	pick(rest, n, b, i + 1, k, mask)
}

go :: proc(rest: [8]int, n, b: int) {
	if b == nb {
		show_partition()
		return
	}
	pick(rest, n, b, 0, sizes[b], 0)
}

partitions :: proc(szs: []int) {
	fmt.print("\npartitions([")
	total := 0
	nb = len(szs)
	for s, i in szs {
		sizes[i] = s
		total += s
		if i > 0 {
			fmt.print(", ")
		}
		fmt.print(s)
	}
	fmt.print("]) -> \n\n")
	all: [8]int
	for i in 0 ..< total {
		all[i] = i + 1
	}
	go(all, total, 0)
}

main :: proc() {
	fmt.println("Tests of the partitions function:")
	partitions({2, 0, 2})
	partitions({1, 1, 1})
}
