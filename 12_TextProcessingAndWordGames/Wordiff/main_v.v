// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to a fixed script and the local word list. See ATTRIBUTION.md.
import os

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from scripted_input instead of the keyboard, and the start word is fixed.
const start_word = 'boat'
const scripted_input = ['alice bob', 'coat', 'cat', 'cart', 'dart', 'dirt', 'dirty', 'dusty']

// Stand-in for os.input(): print the prompt and the next scripted line.
fn read_scripted(mut pos []int, prompt string) string {
	line := scripted_input[pos[0]]
	pos[0]++
	println(prompt + line)
	return line
}

fn is_lower_word(w string) bool {
	if w.len < 3 {
		return false
	}
	for c in w {
		if c < `a` || c > `z` {
			return false
		}
	}
	return true
}

fn capitalize(s string) string {
	if s.len == 0 {
		return s
	}
	return s[..1].to_upper() + s[1..].to_lower()
}

fn is_wordiff(guesses []string, word string, dic map[string]bool, comment bool) bool {
	if word !in dic {
		if comment {
			println('That word is not in my dictionary')
		}
		return false
	}
	if word in guesses {
		if comment {
			println('That word was already used.')
		}
		return false
	}
	prev := guesses[guesses.len - 1]
	if word.len < prev.len {
		return is_wordiff_removal(word, prev, comment)
	} else if word.len > prev.len {
		return is_wordiff_insertion(word, prev, comment)
	}
	return is_wordiff_change(word, prev, comment)
}

fn is_wordiff_removal(new_word string, last_word string, comment bool) bool {
	for i in 0 .. last_word.len {
		if new_word == last_word[..i] + last_word[i + 1..] {
			return true
		}
	}
	if comment {
		println('Word is not derived by removal of one letter.')
	}
	return false
}

fn is_wordiff_insertion(new_word string, last_word string, comment bool) bool {
	mut diff := []int{len: 26}
	for c in new_word {
		diff[int(c) - 97]++
	}
	for c in last_word {
		diff[int(c) - 97]--
	}
	mut extra := 0
	for d in diff {
		if d > 0 {
			extra += d
		}
	}
	if extra != 1 {
		if comment {
			println('More than one character insertion difference.')
		}
		return false
	}
	for i in 0 .. new_word.len {
		if new_word[..i] + new_word[i + 1..] == last_word {
			return true
		}
	}
	if comment {
		println('Word is not derived by insertion of one letter.')
	}
	return false
}

fn is_wordiff_change(new_word string, last_word string, comment bool) bool {
	mut diff := 0
	for i, c in new_word {
		if c != last_word[i] {
			diff++
		}
	}
	if diff != 1 {
		if comment {
			println('More or less than exactly one character changed.')
		}
		return false
	}
	return true
}

// Valid alternative words, in alphabetical order, at most `limit` of them.
fn could_have_got(wordiffs []string, dic map[string]bool, limit int) []string {
	mut found := []string{}
	for w, _ in dic {
		if w !in wordiffs && is_wordiff(wordiffs, w, dic, false) {
			found << w
		}
	}
	found.sort()
	if found.len > limit {
		return found[..limit]
	}
	return found
}

fn main() {
	println('--- WELCOME TO WORDIFF ---')
	println('HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.')
	println('Example: CAT -> COAT -> BOAT -> BOT')
	println('-'.repeat(26))

	println('Initializing dictionary...')
	lines := os.read_lines('rsc/words.txt') or { []string{} }
	mut dic := map[string]bool{}
	for line in lines {
		w := line.trim_space().to_lower()
		if is_lower_word(w) {
			dic[w] = true
		}
	}
	if dic.len == 0 {
		println("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.")
		return
	}

	// The start word must be three or four letters long
	assert start_word in dic && (start_word.len == 3 || start_word.len == 4)
	mut wordiffs := [start_word]

	mut pos := [0]
	names := read_scripted(mut pos, 'Space separated list of contestants (leave empty for single player): ').trim_space()
	mut players := []string{}
	if names.len == 0 {
		players << 'User'
	} else {
		for n in names.fields() {
			players << capitalize(n)
		}
	}
	println('\nStarting word: ${start_word}')

	mut turn := 0
	for {
		name := players[turn % players.len]
		turn++
		word := read_scripted(mut pos, '${name} (${wordiffs[wordiffs.len - 1]}): ').trim_space().to_lower()
		if is_wordiff(wordiffs, word, dic, true) {
			wordiffs << word
		} else {
			println('\nGAME OVER ${name}!')
			suggestions := could_have_got(wordiffs, dic, 10)
			if suggestions.len > 0 {
				println('You could have used: ${suggestions.join(', ')}')
			}
			break
		}
	}
}
