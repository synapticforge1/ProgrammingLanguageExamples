// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

// Returns n when every character of the word is used exactly n times, else 0
fn isogram_level(word string) int {
	mut counts := map[u8]int{}
	for c in word.to_lower() {
		counts[c]++
	}
	mut n := 0
	for _, v in counts {
		if n == 0 {
			n = v
		} else if v != n {
			return 0
		}
	}
	return n
}

fn py_list(v []string) string {
	return '[' + v.map("'${it}'").join(', ') + ']'
}

fn main() {
	lines := os.read_file('rsc/unixdict.txt') or {
		println(err)
		exit(0)
	}.split_into_lines()

	mut isograms := map[int][]string{}
	for line in lines {
		word := line.trim_space()
		n := isogram_level(word)
		if n > 0 {
			isograms[n] << word
		}
	}

	// Largest n first; within a group longest first, then alphabetical
	mut keys := isograms.keys()
	keys.sort(a > b)
	for k in keys {
		mut list := isograms[k].clone()
		list.sort_with_compare(fn (a &string, b &string) int {
			if a.len != b.len {
				return if a.len > b.len { -1 } else { 1 }
			}
			return if *a < *b { -1 } else if *a > *b { 1 } else { 0 }
		})
		isograms[k] = list
		if k > 1 {
			println('(${list.len}) ${k}-isograms: ${py_list(list)}')
		}
	}

	min_chars := 10
	large := isograms[1].filter(it.len > min_chars)
	println('\n(${large.len}) heterograms with more than ${min_chars} chars:')
	println(py_list(large))
}
