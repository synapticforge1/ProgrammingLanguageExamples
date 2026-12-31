// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:slice"
import "core:strconv"

MAX_LEN :: 8

Narcissistics :: struct {
	power:   [10]u64,
	dsum:    [MAX_LEN + 1]u64,
	count:   [10]int,
	len:     int,
	results: [dynamic]u64,
}

check_perm :: proc(n: ^Narcissistics) {
	out: [10]int
	buf: [32]byte
	s := strconv.write_uint(buf[:], n.dsum[0], 10)
	for d in transmute([]byte)s {
		c := int(d) - '0'
		out[c] += 1
		if out[c] > n.count[c] {
			return
		}
	}
	if len(s) == n.len {
		append(&n.results, n.dsum[0])
	}
}

narc2 :: proc(n: ^Narcissistics, pos: int, start: int) {
	if pos == 0 {
		check_perm(n)
		return
	}
	d := start
	for {
		n.dsum[pos - 1] = n.dsum[pos] + n.power[d]
		n.count[d] += 1
		narc2(n, pos - 1, d)
		n.count[d] -= 1
		if d == 0 {
			break
		}
		d -= 1
	}
}

show :: proc(n: ^Narcissistics, k: int) {
	n.len = k
	clear(&n.results)
	for i in 0 ..< 10 {
		p: u64 = 1
		for _ in 0 ..< k {
			p *= u64(i)
		}
		n.power[i] = p
	}
	n.dsum[k] = 0
	narc2(n, k, 9)
	slice.sort(n.results[:])
	fmt.printf("length %d: ", k)
	for r in n.results {
		fmt.printf("%d ", r)
	}
	fmt.println()
}

main :: proc() {
	narc: Narcissistics
	for i in 1 ..= MAX_LEN {
		show(&narc, i)
	}
}
