// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
fn wordle(answer []rune, guess []rune) []int {
	n := guess.len
	mut answer_copy := answer.clone()
	mut result := []int{len: n} // all zero by default
	for i := 0; i < n; i++ {
		if guess[i] == answer_copy[i] {
			answer_copy[i] = rune(0)
			result[i] = 2
		}
	}
	for i := 0; i < n; i++ {
		if result[i] == 2 {
			continue
		}
		ix := answer_copy.index(guess[i])
		if ix >= 0 {
			answer_copy[ix] = rune(0)
			result[i] = 1
		}
	}
	return result
}

fn wordle_report(target string, guess string) string {
	names := ['gray', 'amber', 'green']
	if target.runes().len != 5 {
		return '${target}: Expected 5 character target.'
	}
	if guess.runes().len != 5 {
		return '${guess}: Expected 5 character guess.'
	}
	scores := wordle(target.runes(), guess.runes())
	nums := scores.map(it.str()).join(', ')
	words := scores.map(names[it]).join(' ')
	return '${target} -> ${guess} -> [${nums}] -> ${words}'
}

fn main() {
	pairs := [
		['ALLOW', 'LOLLY'],
		['CHANT', 'LATTE'],
		['ROBIN', 'ALERT'],
		['ROBIN', 'SONIC'],
		['ROBIN', 'ROBIN'],
		['BULLY', 'LOLLY'],
		['ADAPT', 'SÅLÅD'],
		['Ukraine', 'Ukraíne'],
		['BBAAB', 'BBBBBAA'],
		['BBAABBB', 'AABBBAA'],
	]
	println('Target -> Guess -> Scores\n')
	for pair in pairs {
		println(wordle_report(pair[0], pair[1]))
	}
}
