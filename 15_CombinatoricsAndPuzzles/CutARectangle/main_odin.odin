// Rosetta Code: Cut a rectangle - https://rosettacode.org/wiki/Cut_a_rectangle
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

grid: []u8
w, h, last: int
cnt: int
next: [4]int
dir := [4][2]int{{0, -1}, {-1, 0}, {0, 1}, {1, 0}}

walk :: proc(y, x: int) {
	if y == 0 || y == h || x == 0 || x == w {
		cnt += 2
		return
	}
	t := y*(w+1) + x
	grid[t] += 1
	grid[last-t] += 1
	for d, i in dir {
		if grid[t+next[i]] == 0 {
			walk(y+d[0], x+d[1])
		}
	}
	grid[t] -= 1
	grid[last-t] -= 1
}

solve :: proc(hh, ww: int, recur: bool) -> int {
	h = hh
	w = ww

	if h&1 != 0 {
		h, w = w, h
	}
	switch {
	case h&1 == 1:
		return 0
	case w == 1:
		return 1
	case w == 2:
		return h
	case h == 2:
		return w
	}
	cy := h / 2
	cx := w / 2

	delete(grid)
	grid = make([]u8, (h+1)*(w+1))
	last = len(grid) - 1
	next[0] = -1
	next[1] = -w - 1
	next[2] = 1
	next[3] = w + 1

	if recur {
		cnt = 0
	}
	for x := cx + 1; x < w; x += 1 {
		t := cy*(w+1) + x
		grid[t] = 1
		grid[last-t] = 1
		walk(cy-1, x)
	}
	cnt += 1

	if h == w {
		cnt *= 2
	} else if w&1 == 0 && recur {
		solve(w, h, false)
	}
	return cnt
}

main :: proc() {
	for y in 1..=9 {
		for x in 1..=y {
			if x&1 == 0 || y&1 == 0 {
				fmt.printfln("%d x %d: %d", y, x, solve(y, x, true))
			}
		}
	}
}
