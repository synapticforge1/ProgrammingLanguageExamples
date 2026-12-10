// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Transliterated from main_cpp.cpp (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

// Returns true if strings s1 and s2 differ by one character.
fn one_away(s1 string, s2 string) bool {
	if s1.len != s2.len {
		return false
	}
	mut diff := 0
	for i in 0 .. s1.len {
		if s1[i] != s2[i] {
			diff++
			if diff > 1 {
				return false
			}
		}
	}
	return diff == 1
}

// Breadth-first search over the words of the same length, neighbours in word-list order.
fn word_ladder(words []string, from string, to string) {
	mut poss := words.filter(it.len == from.len)
	mut queue := [[from]]
	mut head := 0
	for head < queue.len {
		curr := queue[head]
		head++
		last := curr.last()
		next := poss.filter(one_away(it, last))
		if to in next {
			mut res := curr.clone()
			res << to
			println(res.join(' -> '))
			return
		}
		poss = poss.filter(!one_away(it, last))
		for w in next {
			mut p := curr.clone()
			p << w
			queue << p
		}
	}
	println('${from} can not be turned into ${to}')
}

fn main() {
	text := os.read_file('rsc/unixdict.txt') or {
		eprintln('Cannot open file rsc/unixdict.txt')
		return
	}
	mut words := []string{}
	for line in text.split('\n') {
		w := line.trim_space().to_lower()
		if w.len > 0 {
			words << w
		}
	}
	for p in [['boy', 'man'], ['girl', 'lady'], ['john', 'jane'], ['alien', 'drool'], ['child', 'adult']] {
		word_ladder(words, p[0], p[1])
	}
}
