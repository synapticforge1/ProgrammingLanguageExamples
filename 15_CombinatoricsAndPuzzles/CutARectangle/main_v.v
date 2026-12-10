// Rosetta Code: Cut a rectangle - https://rosettacode.org/wiki/Cut_a_rectangle
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Cutter {
mut:
	grid []u8
	w    int
	h    int
	len  int
	cnt  u64
	next [4]int
}

const dir = [[0, -1], [-1, 0], [0, 1], [1, 0]]

fn (mut c Cutter) walk(y int, x int) {
	if y == 0 || y == c.h || x == 0 || x == c.w {
		c.cnt += 2
		return
	}

	t := y * (c.w + 1) + x
	c.grid[t]++
	c.grid[c.len - t]++

	for i in 0 .. 4 {
		if c.grid[t + c.next[i]] == 0 {
			c.walk(y + dir[i][0], x + dir[i][1])
		}
	}

	c.grid[t]--
	c.grid[c.len - t]--
}

fn (mut c Cutter) solve(hh int, ww int, recur bool) u64 {
	c.h = hh
	c.w = ww

	if c.h & 1 != 0 {
		c.h, c.w = c.w, c.h
	}
	if c.h & 1 != 0 {
		return 0
	}
	if c.w == 1 {
		return 1
	}
	if c.w == 2 {
		return u64(c.h)
	}
	if c.h == 2 {
		return u64(c.w)
	}

	cy := c.h / 2
	cx := c.w / 2

	c.len = (c.h + 1) * (c.w + 1)
	c.grid = []u8{len: c.len}
	c.len--

	c.next[0] = -1
	c.next[1] = -c.w - 1
	c.next[2] = 1
	c.next[3] = c.w + 1

	if recur {
		c.cnt = 0
	}
	for x in cx + 1 .. c.w {
		t := cy * (c.w + 1) + x
		c.grid[t] = 1
		c.grid[c.len - t] = 1
		c.walk(cy - 1, x)
	}
	c.cnt++

	if c.h == c.w {
		c.cnt *= 2
	} else if c.w & 1 == 0 && recur {
		c.solve(c.w, c.h, false)
	}

	return c.cnt
}

fn main() {
	mut c := Cutter{}
	for y in 1 .. 10 {
		for x in 1 .. y + 1 {
			if x & 1 == 0 || y & 1 == 0 {
				println('${y} x ${x}: ${c.solve(y, x, true)}')
			}
		}
	}
}
