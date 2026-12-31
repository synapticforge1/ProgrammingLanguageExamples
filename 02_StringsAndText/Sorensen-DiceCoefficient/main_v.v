// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Adapted from the Rosetta Code V solution (GFDL 1.3), updated for the shared test data. See ATTRIBUTION.md.
// Changes: reads rsc/tasklist_sorenson.txt instead of the embedded names, a one-letter word is one token, bigrams are
// code points, six decimals and the shared output layout (as main_py).
import os

fn tokenize(s string) map[string]int {
	mut counts := map[string]int{}
	for word in s.to_lower().split(' ') {
		w := word.runes()
		if w.len == 1 {
			counts[word]++
			continue
		}
		for i in 0 .. w.len - 1 {
			g := w[i..i + 2].string()
			counts[g]++
		}
	}
	return counts
}

fn dice(a string, b string) f64 {
	ta := tokenize(a)
	tb := tokenize(b)
	mut total_a := 0
	for _, c in ta {
		total_a += c
	}
	mut total_b := 0
	for _, c in tb {
		total_b += c
	}
	if total_a + total_b == 0 {
		return 0.0
	}
	mut inter := 0
	for g, c in ta {
		if g in tb {
			inter += if c < tb[g] { c } else { tb[g] }
		}
	}
	return 2.0 * f64(inter) / f64(total_a + total_b)
}

struct Scored {
	name  string
	score f64
}

fn main() {
	task_names := os.read_file('rsc/tasklist_sorenson.txt')!.split('\n')
	terms := ['Primordial primes', 'Sunkist-Giuliani formula', 'Sieve of Euripides',
		'Chowder numbers']
	for term in terms {
		mut scored := []Scored{}
		for name in task_names {
			scored << Scored{name, dice(term, name)}
		}
		scored.sort_with_compare(fn (a &Scored, b &Scored) int {
			if a.score > b.score {
				return -1
			}
			if a.score < b.score {
				return 1
			}
			// ties: task text descending
			if a.name > b.name {
				return -1
			}
			if a.name < b.name {
				return 1
			}
			return 0
		})
		println('\n${term}:')
		for i in 0 .. 5 {
			println('  ${scored[i].score:.6f}  ${scored[i].name}')
		}
	}
}
