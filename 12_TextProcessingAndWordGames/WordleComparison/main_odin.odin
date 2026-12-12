// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"
import "core:unicode/utf8"

// wordle scores each guess letter: 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer.
wordle :: proc(answer, guess: []rune) -> []int {
	n := len(guess)
	answer_copy := make([]rune, len(answer))
	copy(answer_copy, answer)
	result := make([]int, n) // all zero by default
	for i in 0 ..< n {
		if guess[i] == answer_copy[i] {
			answer_copy[i] = 0
			result[i] = 2
		}
	}
	for i in 0 ..< n {
		if result[i] == 2 {
			continue
		}
		for j in 0 ..< n {
			if answer_copy[j] == guess[i] {
				answer_copy[j] = 0
				result[i] = 1
				break
			}
		}
	}
	return result
}

main :: proc() {
	names := [3]string{"gray", "amber", "green"}
	pairs := [10][2]string{
		{"ALLOW", "LOLLY"},
		{"CHANT", "LATTE"},
		{"ROBIN", "ALERT"},
		{"ROBIN", "SONIC"},
		{"ROBIN", "ROBIN"},
		{"BULLY", "LOLLY"},
		{"ADAPT", "SÅLÅD"},
		{"Ukraine", "Ukraíne"},
		{"BBAAB", "BBBBBAA"},
		{"BBAABBB", "AABBBAA"},
	}
	fmt.print("Target -> Guess -> Scores\n\n")
	for pair in pairs {
		a := utf8.string_to_runes(pair[0])
		g := utf8.string_to_runes(pair[1])
		if len(a) != 5 {
			fmt.printf("%s: Expected 5 character target.\n", pair[0])
		} else if len(g) != 5 {
			fmt.printf("%s: Expected 5 character guess.\n", pair[1])
		} else {
			res := wordle(a, g)
			nums, words: strings.Builder
			for r, i in res {
				if i > 0 {
					strings.write_string(&nums, ", ")
					strings.write_string(&words, " ")
				}
				fmt.sbprint(&nums, r)
				strings.write_string(&words, names[r])
			}
			fmt.printf("%s -> %s -> [%s] -> %s\n", pair[0], pair[1], strings.to_string(nums), strings.to_string(words))
		}
	}
}
