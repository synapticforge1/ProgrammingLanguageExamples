// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

const local_path = 'rsc/unixdict.txt'

fn digit(c u8) u8 {
	return match c {
		`a`, `b`, `c` { `2` }
		`d`, `e`, `f` { `3` }
		`g`, `h`, `i` { `4` }
		`j`, `k`, `l` { `5` }
		`m`, `n`, `o` { `6` }
		`p`, `q`, `r`, `s` { `7` }
		`t`, `u`, `v` { `8` }
		`w`, `x`, `y`, `z` { `9` }
		else { 0 }
	}
}

// digit text of a word, or none when it has a character outside a-z
fn to_num(w string) ?string {
	mut sb := []u8{}
	for c in w.bytes() {
		d := digit(c)
		if d == 0 {
			return none
		}
		sb << d
	}
	return sb.bytestr()
}

fn main() {
	text := os.read_file(local_path) or {
		println("Error: The file '${local_path}' was not found.")
		return
	}
	words := text.to_lower().fields()
	mut word_set := map[string]bool{}
	mut num2words := map[string][]string{}
	mut reject := 0
	for word in words {
		word_set[word] = true
		num := to_num(word) or {
			reject++
			continue
		}
		num2words[num] << word
	}
	mut more_than_one := 0
	mut max_per_num := 0
	for _, v in num2words {
		if v.len > 1 {
			more_than_one++
		}
		if v.len > max_per_num {
			max_per_num = v.len
		}
	}
	println("Read ${words.len} words from '${local_path}'")
	println('\nThere are ${words.len - reject} words in ${local_path} which can be represented by the Textonyms mapping.')
	println('They require ${num2words.len} digit combinations to represent them.')
	println('${more_than_one} digit combinations represent Textonyms.')
	println('\nThe numbers mapping to the most words map to ${max_per_num} words each:')
	mut most := []string{}
	for k, v in num2words {
		if v.len == max_per_num {
			most << k
		}
	}
	most.sort()
	for k in most {
		println('  ${k} maps to: ${num2words[k].join(', ')}')
	}

	// Interactive conversions: fixed moves instead of stdin, so the output is deterministic
	for mv in ['269', 'paw', 'home', '12', '9999999999', ''] {
		println('\nType a number or a word to get the translation and textonyms: ${mv}')
		inp := mv.trim_space().to_lower()
		if inp == '' {
			println('Thank you')
			break
		}
		if inp.bytes().all(it >= `2` && it <= `9`) {
			if inp in num2words {
				println('  Number ${inp} has the following textonyms in the dictionary: ${num2words[inp].join(', ')}')
			} else {
				println('  Number ${inp} has no textonyms in the dictionary.')
			}
		} else if num := to_num(inp) {
			w := num2words[num] or { []string{} }
			not := if inp in word_set { '' } else { "n't" }
			println('  Word ${inp} is${not} in the dictionary and is number ${num} with textonyms: ${w.join(', ')}')
		} else {
			println("  I don't understand '${inp}'")
		}
	}
}
