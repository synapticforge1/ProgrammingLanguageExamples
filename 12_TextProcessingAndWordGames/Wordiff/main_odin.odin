// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from scripted_input instead of the keyboard, and the start word is fixed.
START_WORD :: "boat"

scripted_input := [?]string{"alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty"}
script_pos := 0

// read_line stands in for reading a line: print the prompt and the next scripted line.
read_line :: proc(prompt: string) -> string {
	line := scripted_input[script_pos]
	script_pos += 1
	fmt.println(strings.concatenate({prompt, line}, context.temp_allocator))
	return line
}

valid_word :: proc(w: string) -> bool {
	if len(w) < 3 {
		return false
	}
	for i in 0 ..< len(w) {
		if w[i] < 'a' || w[i] > 'z' {
			return false
		}
	}
	return true
}

load_dictionary :: proc(fname: string) -> map[string]bool {
	dic := make(map[string]bool)
	data, err := os.read_entire_file(fname, context.allocator)
	if err != nil {
		fmt.println("File not found:", fname)
		return dic
	}
	text := string(data)
	for line in strings.split_lines_iterator(&text) {
		w := strings.to_lower(strings.trim_space(line))
		if valid_word(w) {
			dic[w] = true
		}
	}
	return dic
}

capitalize :: proc(s: string) -> string {
	if s == "" {
		return s
	}
	return strings.concatenate({strings.to_upper(s[:1]), strings.to_lower(s[1:])})
}

get_players :: proc() -> [dynamic]string {
	names := strings.trim_space(read_line("Space separated list of contestants (leave empty for single player): "))
	out: [dynamic]string
	if names == "" {
		append(&out, "User")
		return out
	}
	for n in strings.fields(names) {
		append(&out, capitalize(n))
	}
	return out
}

contains :: proc(list: []string, w: string) -> bool {
	for x in list {
		if x == w {
			return true
		}
	}
	return false
}

is_wordiff :: proc(wordiffs: []string, word: string, dic: map[string]bool, comment: bool) -> bool {
	if word not_in dic {
		if comment {
			fmt.println("That word is not in my dictionary")
		}
		return false
	}
	if contains(wordiffs, word) {
		if comment {
			fmt.println("That word was already used.")
		}
		return false
	}
	prev := wordiffs[len(wordiffs) - 1]
	if len(word) < len(prev) {
		return is_wordiff_removal(word, prev, comment)
	} else if len(word) > len(prev) {
		return is_wordiff_insertion(word, prev, comment)
	}
	return is_wordiff_change(word, prev, comment)
}

// without reports whether s with the byte at index i removed equals t.
without :: proc(s: string, i: int, t: string) -> bool {
	if len(s) - 1 != len(t) {
		return false
	}
	return s[:i] == t[:i] && s[i + 1:] == t[i:]
}

is_wordiff_removal :: proc(word, prev: string, comment: bool) -> bool {
	ans := false
	for i in 0 ..< len(prev) {
		if without(prev, i, word) {
			ans = true
			break
		}
	}
	if !ans && comment {
		fmt.println("Word is not derived by removal of one letter.")
	}
	return ans
}

is_wordiff_insertion :: proc(word, prev: string, comment: bool) -> bool {
	diff: [26]int
	for i in 0 ..< len(word) {
		diff[word[i] - 'a'] += 1
	}
	for i in 0 ..< len(prev) {
		diff[prev[i] - 'a'] -= 1
	}
	extra := 0
	for d in diff {
		if d > 0 {
			extra += d
		}
	}
	if extra != 1 {
		if comment {
			fmt.println("More than one character insertion difference.")
		}
		return false
	}
	ans := false
	for i in 0 ..< len(word) {
		if without(word, i, prev) {
			ans = true
			break
		}
	}
	if !ans && comment {
		fmt.println("Word is not derived by insertion of one letter.")
	}
	return ans
}

is_wordiff_change :: proc(word, prev: string, comment: bool) -> bool {
	diffcount := 0
	for i in 0 ..< len(word) {
		if word[i] != prev[i] {
			diffcount += 1
		}
	}
	if diffcount != 1 {
		if comment {
			fmt.println("More or less than exactly one character changed.")
		}
		return false
	}
	return true
}

// could_have_got returns valid alternative words in alphabetical order, at most limit of them.
could_have_got :: proc(wordiffs: []string, dic: map[string]bool, limit: int) -> []string {
	found: [dynamic]string
	for w in dic {
		if !contains(wordiffs, w) && is_wordiff(wordiffs, w, dic, false) {
			append(&found, w)
		}
	}
	slice.sort(found[:])
	if len(found) > limit {
		return found[:limit]
	}
	return found[:]
}

main :: proc() {
	fmt.println("--- WELCOME TO WORDIFF ---")
	fmt.println("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.")
	fmt.println("Example: CAT -> COAT -> BOAT -> BOT")
	fmt.println(strings.repeat("-", 26, context.temp_allocator))

	fmt.println("Initializing dictionary...")
	dic := load_dictionary("rsc/words.txt")
	if len(dic) == 0 {
		fmt.println("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.")
		return
	}

	// The start word must be three or four letters long
	if START_WORD not_in dic || (len(START_WORD) != 3 && len(START_WORD) != 4) {
		panic("bad start word")
	}
	wordiffs: [dynamic]string
	append(&wordiffs, START_WORD)

	players := get_players()
	fmt.printf("\nStarting word: %s\n", START_WORD)

	for turn := 0; ; turn += 1 {
		name := players[turn % len(players)]
		prompt := fmt.tprintf("%s (%s): ", name, wordiffs[len(wordiffs) - 1])
		word := strings.to_lower(strings.trim_space(read_line(prompt)), context.temp_allocator)
		if is_wordiff(wordiffs[:], word, dic, true) {
			append(&wordiffs, word)
		} else {
			fmt.printf("\nGAME OVER %s!\n", name)
			suggestions := could_have_got(wordiffs[:], dic, 10)
			if len(suggestions) > 0 {
				fmt.println("You could have used:", strings.join(suggestions, ", ", context.temp_allocator))
			}
			break
		}
	}
}
