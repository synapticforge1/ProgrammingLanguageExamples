// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"

LOCAL_PATH :: "rsc/unixdict.txt"

digit_of :: proc(c: u8) -> u8 {
	switch c {
	case 'a', 'b', 'c':
		return '2'
	case 'd', 'e', 'f':
		return '3'
	case 'g', 'h', 'i':
		return '4'
	case 'j', 'k', 'l':
		return '5'
	case 'm', 'n', 'o':
		return '6'
	case 'p', 'q', 'r', 's':
		return '7'
	case 't', 'u', 'v':
		return '8'
	case 'w', 'x', 'y', 'z':
		return '9'
	}
	return 0
}

// the digit string of a word, or ok = false when it has a letter outside a-z
to_number :: proc(word: string) -> (num: string, ok: bool) {
	b: strings.Builder
	for i in 0 ..< len(word) {
		d := digit_of(word[i])
		if d == 0 {
			return "", false
		}
		strings.write_byte(&b, d)
	}
	return strings.to_string(b), true
}

join :: proc(words: []string) -> string {
	return strings.join(words, ", ")
}

main :: proc() {
	data, err := os.read_entire_file(LOCAL_PATH, context.allocator)
	if err != nil {
		os.exit(1)
	}

	num2words: map[string][dynamic]string
	in_dict: map[string]bool
	total := 0
	reject := 0

	text := strings.to_lower(string(data))
	for word in strings.fields(text) {
		total += 1
		num, ok := to_number(word)
		if ok {
			list := num2words[num]
			append(&list, word)
			num2words[num] = list
			in_dict[word] = true
		} else {
			reject += 1
		}
	}

	more_than_one := 0
	most := 0
	keys: [dynamic]string
	for k, v in num2words {
		append(&keys, k)
		if len(v) > 1 {
			more_than_one += 1
		}
		if len(v) > most {
			most = len(v)
		}
	}
	slice.sort(keys[:])

	fmt.printf("Read %d words from '%s'\n", total, LOCAL_PATH)
	fmt.printf("\nThere are %d words in %s which can be represented by the Textonyms mapping.\n", total - reject, LOCAL_PATH)
	fmt.printf("They require %d digit combinations to represent them.\n", len(num2words))
	fmt.printf("%d digit combinations represent Textonyms.\n", more_than_one)
	fmt.printf("\nThe numbers mapping to the most words map to %d words each:\n", most)
	for k in keys {
		if len(num2words[k]) == most {
			fmt.printf("  %s maps to: %s\n", k, join(num2words[k][:]))
		}
	}

	// Interactive conversions: fixed moves instead of stdin, so the output is deterministic
	script := [?]string{"269", "paw", "home", "12", "9999999999", ""}
	for move in script {
		fmt.printf("\nType a number or a word to get the translation and textonyms: %s\n", move)
		if len(move) == 0 {
			fmt.println("Thank you")
			break
		}
		digits := true
		letters := true
		for i in 0 ..< len(move) {
			if move[i] < '2' || move[i] > '9' {
				digits = false
			}
			if digit_of(move[i]) == 0 {
				letters = false
			}
		}
		if digits {
			if list, found := num2words[move]; found {
				fmt.printf("  Number %s has the following textonyms in the dictionary: %s\n", move, join(list[:]))
			} else {
				fmt.printf("  Number %s has no textonyms in the dictionary.\n", move)
			}
		} else if letters {
			num, _ := to_number(move)
			list := num2words[num]
			fmt.printf("  Word %s is%s in the dictionary and is number %s with textonyms: %s\n",
				move, "" if move in in_dict else "n't", num, join(list[:]))
		} else {
			fmt.printf("  I don't understand '%s'\n", move)
		}
	}
}
