// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

const dirs = [[1, 0], [0, 1], [1, 1], [1, -1], [-1, 0], [0, -1], [-1, -1], [-1, 1]]
const n_rows = 10
const n_cols = 10
const grid_size = n_rows * n_cols
const min_words = 25

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
struct Rng {
mut:
	state u32
}

// next pseudo-random integer in 0..n-1
fn (mut g Rng) rnd(n int) int {
	g.state = g.state * u32(1664525) + u32(1013904223)
	return int((g.state >> 8) % u32(n))
}

fn (mut g Rng) shuffle(mut a []string) {
	for i := a.len - 1; i > 0; i-- {
		j := g.rnd(i + 1)
		t := a[i]
		a[i] = a[j]
		a[j] = t
	}
}

struct Grid {
mut:
	num_attempts int
	cells        [][]u8
	solutions    []string
}

fn new_grid() Grid {
	mut cells := [][]u8{}
	for _ in 0 .. n_rows {
		cells << []u8{len: n_cols, init: u8(` `)}
	}
	return Grid{
		cells: cells
	}
}

fn read_words(filename string) []string {
	lines := os.read_lines(filename) or { panic('cannot read ${filename}') }
	mut words := []string{}
	for line in lines {
		s := line.trim_space().to_lower()
		if s.len < 3 || s.len > n_cols {
			continue
		}
		mut ok := true
		for ch in s {
			if ch < u8(`a`) || ch > u8(`z`) {
				ok = false
				break
			}
		}
		if ok {
			words << s
		}
	}
	return words
}

fn place_message(mut grid Grid, mut rng Rng, msg string) int {
	mut clean := []u8{}
	for ch in msg.to_upper() {
		if ch >= u8(`A`) && ch <= u8(`Z`) {
			clean << ch
		}
	}
	message_len := clean.len
	if message_len > 0 && message_len < grid_size {
		gap_size := grid_size / message_len
		for i in 0 .. message_len {
			pos := i * gap_size + rng.rnd(gap_size + 1)
			grid.cells[pos / n_cols][pos % n_cols] = clean[i]
		}
		return message_len
	}
	return 0
}

fn try_location(mut grid Grid, word string, direction int, pos int) int {
	r := pos / n_cols
	c := pos % n_cols
	length := word.len
	dc := dirs[direction][0]
	dr := dirs[direction][1]

	// check bounds
	if (dc == 1 && (length + c) > n_cols) || (dc == -1 && (length - 1) > c)
		|| (dr == 1 && (length + r) > n_rows) || (dr == -1 && (length - 1) > r) {
		return 0
	}

	mut rr := r
	mut cc := c
	mut overlaps := 0

	// check cells
	for i in 0 .. length {
		if grid.cells[rr][cc] != u8(` `) && grid.cells[rr][cc] != word[i] {
			return 0
		}
		cc += dc
		rr += dr
	}

	rr = r
	cc = c
	// place
	for i in 0 .. length {
		if grid.cells[rr][cc] == word[i] {
			overlaps++
		} else {
			grid.cells[rr][cc] = word[i]
		}
		if i < length - 1 {
			cc += dc
			rr += dr
		}
	}

	letters_placed := length - overlaps
	if letters_placed > 0 {
		pad := ' '.repeat(if length < 10 { 10 - length } else { 0 })
		grid.solutions << '${word}${pad} (${c},${r})(${cc},${rr})'
	}
	return letters_placed
}

fn try_place_word(mut grid Grid, mut rng Rng, word string) int {
	rand_dir := rng.rnd(dirs.len)
	rand_pos := rng.rnd(grid_size)
	for d in 0 .. dirs.len {
		direction := (d + rand_dir) % dirs.len
		for p in 0 .. grid_size {
			pos := (p + rand_pos) % grid_size
			letters_placed := try_location(mut grid, word, direction, pos)
			if letters_placed > 0 {
				return letters_placed
			}
		}
	}
	return 0
}

fn create_word_search(mut words []string, mut rng Rng) Grid {
	mut grid := new_grid()
	mut num_attempts := 0
	for num_attempts < 100 {
		num_attempts++
		rng.shuffle(mut words)
		grid = new_grid()
		message_len := place_message(mut grid, mut rng, 'Rosetta Code')
		target := grid_size - message_len
		mut cells_filled := 0
		for word in words {
			cells_filled += try_place_word(mut grid, mut rng, word)
			if cells_filled == target {
				if grid.solutions.len >= min_words {
					grid.num_attempts = num_attempts
					return grid
				}
				break // grid is full but we didn't pack enough words, start over
			}
		}
	}
	return grid
}

fn print_result(grid Grid) {
	if grid.num_attempts == 0 {
		println('No grid to display')
		return
	}
	size := grid.solutions.len
	println('Attempts: ${grid.num_attempts}')
	println('Number of words: ${size}')
	println('\n     0  1  2  3  4  5  6  7  8  9\n')
	for r in 0 .. n_rows {
		mut line := '${r}   '
		for c in 0 .. n_cols {
			line += ' ${grid.cells[r][c].ascii_str()} '
		}
		println(line)
	}
	println('')
	for i := 0; i < size - 1; i += 2 {
		println('${grid.solutions[i]}   ${grid.solutions[i + 1]}')
	}
	if size % 2 == 1 {
		println(grid.solutions[size - 1])
	}
}

fn main() {
	mut words := read_words('rsc/unixdict.txt')
	mut rng := Rng{
		state: 12345
	}
	print_result(create_word_search(mut words, mut rng))
}
