// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Tokens are slices of the lowercased text (bigrams are two UTF-8 code points); a multiset is a sorted token list.
package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"
import "core:unicode/utf8"

// convert a phrase into a sorted list of bigram tokens of its words
tokenizetext :: proc(txt: string) -> [dynamic]string {
	arr: [dynamic]string
	lower := strings.to_lower(txt)
	for word in strings.split(lower, " ") {
		if len(word) == 0 {
			continue
		}
		prev_start, pos, count := 0, 0, 0
		for pos < len(word) {
			_, size := utf8.decode_rune_in_string(word[pos:])
			if count >= 1 {
				append(&arr, word[prev_start:pos + size])
			}
			prev_start = pos
			pos += size
			count += 1
		}
		if count == 1 {
			append(&arr, word)
		}
	}
	slice.sort_by(arr[:], proc(a, b: string) -> bool {return a < b})
	return arr
}

// Sorenson-Dice similarity of multisets
sorenson_dice :: proc(text1, text2: string) -> f64 {
	bc1 := tokenizetext(text1)
	bc2 := tokenizetext(text2)
	inter, i, j := 0, 0, 0
	for i < len(bc1) && j < len(bc2) {
		if bc1[i] < bc2[j] {
			i += 1
		} else if bc1[i] > bc2[j] {
			j += 1
		} else {
			inter += 1
			i += 1
			j += 1
		}
	}
	return 2 * f64(inter) / f64(len(bc1) + len(bc2))
}

Scored :: struct {
	val:  f64,
	task: string,
}

main :: proc() {
	data, err := os.read_entire_file_from_path("rsc/tasklist_sorenson.txt", context.allocator)
	if err != nil {
		fmt.eprintln("cannot read rsc/tasklist_sorenson.txt")
		os.exit(1)
	}
	alltasks := strings.split(string(data), "\n")
	scored := make([]Scored, len(alltasks))
	for testtext in ([]string{"Primordial primes", "Sunkist-Giuliani formula", "Sieve of Euripides", "Chowder numbers"}) {
		for t, k in alltasks {
			scored[k] = Scored{sorenson_dice(testtext, t), t}
		}
		// value descending, ties by task text descending
		slice.sort_by(scored, proc(a, b: Scored) -> bool {
			if a.val != b.val {
				return a.val > b.val
			}
			return a.task > b.task
		})
		fmt.printf("\n%s:\n", testtext)
		for s in scored[:5] {
			fmt.printf("  %.6f  %s\n", s.val, s.task)
		}
	}
}
