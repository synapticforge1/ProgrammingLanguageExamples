// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strings"

words: [dynamic]string

// Returns true if strings s1 and s2 (same length) differ by exactly one character.
one_away :: proc(s1, s2: string) -> bool {
	diff := 0
	for i in 0 ..< len(s1) {
		if s1[i] != s2[i] {
			diff += 1
			if diff > 1 {
				return false
			}
		}
	}
	return diff == 1
}

find :: proc(w: string) -> int {
	for x, i in words {
		if x == w {
			return i
		}
	}
	return -1
}

// Breadth-first search over the words of the same length, neighbours in word-list order.
word_ladder :: proc(from, to: string) {
	s := find(from)
	t := find(to)
	if s < 0 {
		fmt.printfln("Word '%s' not in dictionary.", from)
		return
	}
	if t < 0 {
		fmt.printfln("Word '%s' not in dictionary.", to)
		return
	}
	n_len := len(from)
	count := len(words)
	parent := make([]int, count)
	queue := make([]int, count)
	defer delete(parent)
	defer delete(queue)
	for i in 0 ..< count {
		parent[i] = -2
	}
	head, tail := 0, 0
	parent[s] = -1
	queue[tail] = s
	tail += 1
	for head < tail {
		cur := queue[head]
		head += 1
		for i in 0 ..< count {
			if parent[i] != -2 || len(words[i]) != n_len || !one_away(words[i], words[cur]) {
				continue
			}
			parent[i] = cur
			if i == t {
				path: [dynamic]int
				defer delete(path)
				for k := i; k != -1; k = parent[k] {
					append(&path, k)
				}
				for k := len(path) - 1; k >= 0; k -= 1 {
					fmt.print(words[path[k]], k > 0 ? " -> " : "\n", sep = "")
				}
				return
			}
			queue[tail] = i
			tail += 1
		}
	}
	fmt.printfln("%s can not be turned into %s", from, to)
}

main :: proc() {
	data, err := os.read_entire_file("rsc/unixdict.txt", context.allocator)
	if err != nil {
		os.exit(1)
	}
	text := strings.to_lower(string(data))
	for line in strings.split_lines_iterator(&text) {
		w := strings.trim_space(line)
		if len(w) == 0 {
			continue
		}
		append(&words, w)
	}
	word_ladder("boy", "man")
	word_ladder("girl", "lady")
	word_ladder("john", "jane")
	word_ladder("alien", "drool")
	word_ladder("child", "adult")
}
