// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// N-stream merge: keep one buffered item per stream, write the smallest, then refill from that stream.
package main

import "core:fmt"

main :: proc() {
	f := [3][]string{
		{"ant", "cat", "emu", "hen"},
		{"bee", "cat", "dog", "hen", "owl"},
		{"ape", "bat", "dog", "fox", "yak"},
	}
	pos: [3]int
	for {
		best := -1
		for i in 0 ..< len(f) {
			if pos[i] >= len(f[i]) {
				continue
			}
			if best < 0 || f[i][pos[i]] < f[best][pos[best]] {
				best = i
			}
		}
		if best < 0 {
			break
		}
		fmt.println(f[best][pos[best]])
		pos[best] += 1
	}
}
