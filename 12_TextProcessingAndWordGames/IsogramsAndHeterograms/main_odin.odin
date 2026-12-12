// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strings"

count_char :: proc(s: string, c: u8) -> int {
	res := 0
	for i in 0 ..< len(s) {
		if s[i] == c {
			res += 1
		}
	}
	return res
}

// Returns n when every character of the word is used exactly n times, else 0
isogram_level :: proc(s: string) -> int {
	first := count_char(s, s[0])
	for i in 0 ..< len(s) {
		if count_char(s, s[i]) != first {
			return 0
		}
	}
	return first
}

// Order: level descending, then length descending, then alphabetical
before :: proc(a, b: string) -> bool {
	la, lb := isogram_level(a), isogram_level(b)
	if la != lb {
		return la > lb
	}
	if len(a) != len(b) {
		return len(a) > len(b)
	}
	return a < b
}

insertion_sort :: proc(v: []string) {
	for i in 1 ..< len(v) {
		x := v[i]
		j := i
		for j > 0 && before(x, v[j - 1]) {
			v[j] = v[j - 1]
			j -= 1
		}
		v[j] = x
	}
}

// Prints v as a Python-style list: ['a', 'b']
print_list :: proc(v: []string) {
	fmt.print("[")
	for w, i in v {
		fmt.printf("%s'%s'", i > 0 ? ", " : "", w)
	}
	fmt.println("]")
}

main :: proc() {
	data, err := os.read_entire_file("rsc/unixdict.txt", context.allocator)
	if err != nil {
		fmt.println("Error: could not open rsc/unixdict.txt")
		return
	}
	text := string(data)

	words: [dynamic]string
	for line in strings.split_lines_iterator(&text) {
		w := strings.trim_space(line)
		if len(w) > 0 {
			append(&words, w)
		}
	}

	isograms: [dynamic]string
	for w in words {
		if isogram_level(w) > 1 {
			append(&isograms, w)
		}
	}
	insertion_sort(isograms[:])

	// One line per n, from the largest n down
	i := 0
	for i < len(isograms) {
		n := isogram_level(isograms[i])
		j := i
		for j < len(isograms) && isogram_level(isograms[j]) == n {
			j += 1
		}
		fmt.printf("(%d) %d-isograms: ", j - i, n)
		print_list(isograms[i:j])
		i = j
	}

	clear(&isograms)
	for w in words {
		if isogram_level(w) == 1 && len(w) > 10 {
			append(&isograms, w)
		}
	}
	insertion_sort(isograms[:])

	fmt.println()
	fmt.printf("(%d) heterograms with more than 10 chars:\n", len(isograms))
	print_list(isograms[:])
}
