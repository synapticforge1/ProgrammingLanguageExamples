// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strings"

dirs := [8][2]int{{1, 0}, {0, 1}, {1, 1}, {1, -1}, {-1, 0}, {0, -1}, {-1, -1}, {-1, 1}}

N_ROWS :: 10
N_COLS :: 10
GRID_SIZE :: N_ROWS * N_COLS
MIN_WORDS :: 25

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
state: u32 = 12345

// rnd returns the next pseudo-random integer in 0..n-1.
rnd :: proc(n: int) -> int {
	state = state * 1664525 + 1013904223
	return int((state >> 8) % u32(n))
}

shuffle :: proc(a: []string) {
	for i := len(a) - 1; i > 0; i -= 1 {
		j := rnd(i + 1)
		a[i], a[j] = a[j], a[i]
	}
}

Grid :: struct {
	num_attempts: int,
	cells:        [N_ROWS][N_COLS]u8,
	solutions:    [dynamic]string,
}

read_words :: proc(file_name: string) -> [dynamic]string {
	data, err := os.read_entire_file(file_name, context.allocator)
	if err != nil {
		fmt.eprintln("cannot open", file_name)
		os.exit(1)
	}
	words: [dynamic]string
	text := string(data)
	for line in strings.split_lines_iterator(&text) {
		word := strings.to_lower(strings.trim_space(line))
		if len(word) < 3 || len(word) > N_COLS {
			continue
		}
		ok := true
		for i := 0; i < len(word); i += 1 {
			if word[i] < 'a' || word[i] > 'z' {
				ok = false
				break
			}
		}
		if ok {
			append(&words, word)
		}
	}
	return words
}

create_word_search :: proc(words: []string) -> ^Grid {
	gr: ^Grid
	for num_attempts := 1; num_attempts <= 100; num_attempts += 1 {
		shuffle(words)
		gr = new(Grid)
		for r in 0 ..< N_ROWS {
			for c in 0 ..< N_COLS {
				gr.cells[r][c] = ' '
			}
		}
		message_len := place_message(gr, "Rosetta Code")
		target := GRID_SIZE - message_len
		cells_filled := 0
		for word in words {
			cells_filled += try_place_word(gr, word)
			if cells_filled == target {
				if len(gr.solutions) >= MIN_WORDS {
					gr.num_attempts = num_attempts
					return gr
				}
				break // grid is full but we didn't pack enough words, start over
			}
		}
	}
	return gr
}

place_message :: proc(gr: ^Grid, msg: string) -> int {
	clean: [dynamic]u8
	for ch in transmute([]u8)strings.to_upper(msg) {
		if ch >= 'A' && ch <= 'Z' {
			append(&clean, ch)
		}
	}
	message_len := len(clean)
	if message_len > 0 && message_len < GRID_SIZE {
		gap_size := GRID_SIZE / message_len
		for i := 0; i < message_len; i += 1 {
			pos := i * gap_size + rnd(gap_size + 1)
			gr.cells[pos / N_COLS][pos % N_COLS] = clean[i]
		}
		return message_len
	}
	return 0
}

try_place_word :: proc(gr: ^Grid, word: string) -> int {
	rand_dir := rnd(len(dirs))
	rand_pos := rnd(GRID_SIZE)
	for d := 0; d < len(dirs); d += 1 {
		dir := (d + rand_dir) % len(dirs)
		for p := 0; p < GRID_SIZE; p += 1 {
			pos := (p + rand_pos) % GRID_SIZE
			letters_placed := try_location(gr, word, dir, pos)
			if letters_placed > 0 {
				return letters_placed
			}
		}
	}
	return 0
}

try_location :: proc(gr: ^Grid, word: string, dir, pos: int) -> int {
	r := pos / N_COLS
	c := pos % N_COLS
	length := len(word)
	dc, dr := dirs[dir][0], dirs[dir][1]

	// check bounds
	if (dc == 1 && length + c > N_COLS) || (dc == -1 && length - 1 > c) ||
	   (dr == 1 && length + r > N_ROWS) || (dr == -1 && length - 1 > r) {
		return 0
	}

	rr, cc, i, overlaps := r, c, 0, 0

	// check cells
	for i < length {
		if gr.cells[rr][cc] != ' ' && gr.cells[rr][cc] != word[i] {
			return 0
		}
		cc += dc
		rr += dr
		i += 1
	}

	rr, cc, i = r, c, 0
	// place
	for i < length {
		if gr.cells[rr][cc] == word[i] {
			overlaps += 1
		} else {
			gr.cells[rr][cc] = word[i]
		}
		if i < length - 1 {
			cc += dc
			rr += dr
		}
		i += 1
	}

	letters_placed := length - overlaps
	if letters_placed > 0 {
		append(&gr.solutions, fmt.aprintf("%-10s (%d,%d)(%d,%d)", word, c, r, cc, rr))
	}
	return letters_placed
}

print_result :: proc(gr: ^Grid) {
	if gr == nil || gr.num_attempts == 0 {
		fmt.println("No grid to display")
		return
	}
	size := len(gr.solutions)
	fmt.println("Attempts:", gr.num_attempts)
	fmt.println("Number of words:", size)
	fmt.println("\n     0  1  2  3  4  5  6  7  8  9\n")
	for r in 0 ..< N_ROWS {
		fmt.printf("%d   ", r)
		for c in 0 ..< N_COLS {
			fmt.printf(" %c ", gr.cells[r][c])
		}
		fmt.println()
	}
	fmt.println()
	for i := 0; i < size - 1; i += 2 {
		fmt.printf("%s   %s\n", gr.solutions[i], gr.solutions[i + 1])
	}
	if size % 2 == 1 {
		fmt.println(gr.solutions[size - 1])
	}
}

main :: proc() {
	words := read_words("rsc/unixdict.txt")
	print_result(create_word_search(words[:]))
}
