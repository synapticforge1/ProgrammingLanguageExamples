// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_py.py (the Rosetta Code V solution implements a different algorithm). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D102): the run times go to stderr, as in the other languages.
import math
import time

const maxn = 7

// All arrangements of the characters of s by position, in lexicographic index order (like itertools.permutations).
fn permute(s string, mut used []bool, cur string, mut out []string) {
	if cur.len == s.len {
		out << cur
		return
	}
	for i in 0 .. s.len {
		if used[i] {
			continue
		}
		used[i] = true
		permute(s, mut used, cur + s[i..i + 1], mut out)
		used[i] = false
	}
}

fn permutations(s string) []string {
	mut out := []string{}
	mut used := []bool{len: s.len}
	permute(s, mut used, '', mut out)
	return out
}

fn all_chars(n int) string {
	return 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'[..n]
}

fn check(sp string, allperms []string) {
	for p in allperms {
		if !sp.contains(p) {
			eprintln('Not every permutation is in the superpermutation')
			exit(1)
		}
	}
}

// Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
fn s_perm0(n int) string {
	allperms := permutations(all_chars(n))
	mut sp := allperms[0]
	mut tofind := map[string]bool{}
	for p in allperms[1..] {
		tofind[p] = true
	}
	for tofind.len > 0 {
		mut done := false
		for skip := 1; skip < n && !done; skip++ {
			tail := sp[sp.len - n..][..skip]
			for trial_add in permutations(tail) {
				trial_perm := (sp + trial_add)[sp.len + trial_add.len - n..]
				if trial_perm in tofind {
					sp += trial_add
					tofind.delete(trial_perm)
					done = true
					break
				}
			}
		}
		if !done {
			eprintln('no progress')
			exit(1)
		}
	}
	check(sp, allperms)
	return sp
}

// Concatenate all perms, last to first, if not already part of the concatenation.
fn s_perm1(n int) string {
	mut allperms := permutations(all_chars(n))
	allperms.sort()
	mut sp := ''
	for i := allperms.len - 1; i >= 0; i-- {
		if !sp.contains(allperms[i]) {
			sp += allperms[i]
		}
	}
	check(sp, allperms)
	return sp
}

// Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
fn s_perm2(n int) string {
	mut allperms := permutations(all_chars(n))
	allperms.sort()
	mut sp := ''
	mut lo := 0
	mut hi := allperms.len // perms[lo..hi] remain
	for lo < hi {
		a := allperms[lo]
		lo++
		if !sp.contains(a) {
			sp += a
		}
		if lo < hi {
			hi--
			b := allperms[hi]
			if !sp.contains(b) {
				sp += b
			}
		}
	}
	check(sp, allperms)
	return sp
}

// First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
fn s_perm3(n int, sign int) string {
	mut allperms := permutations(all_chars(n))
	allperms.sort()
	mut perms := allperms.clone()
	mut sp := ''
	for perms.len > 0 {
		lastn := if sp.len < n { sp } else { sp[sp.len - n..] }
		mut best := 0
		mut best_val := -1000000
		for i, p in perms {
			mut score := 0
			for j := 0; j < p.len && j < lastn.len; j++ {
				if p[j] == lastn[j] {
					score++
				}
			}
			if sign * score > best_val {
				best_val = sign * score
				best = i
			}
		}
		nxt := perms[best]
		perms.delete(best)
		if !sp.contains(nxt) {
			sp += nxt
		}
	}
	check(sp, allperms)
	return sp
}

fn s_perm3_max(n int) string {
	return s_perm3(n, 1)
}

fn s_perm3_min(n int) string {
	return s_perm3(n, -1)
}

struct Algo {
	name string
	doc  string
	func fn (int) string @[required]
}

fn main() {
	algos := [
		Algo{'s_perm0', 'Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars', s_perm0},
		Algo{'s_perm1', 'Uses algorithm of concatenating all perms in order if not already part\nof concatenation.', s_perm1},
		Algo{'s_perm2', 'Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.', s_perm2},
		Algo{'s_perm3_max', 'Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...', s_perm3_max},
		Algo{'s_perm3_min', 'Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...', s_perm3_min},
	]
	mut longest := []int{len: maxn + 1}
	mut f := 1
	for n in 0 .. maxn + 1 {
		if n > 0 {
			f *= n
		}
		longest[n] = f * n
	}

	println('Generate a short Superpermutation of n characters A... as a string using various algorithms.')
	mut weights := []f64{len: algos.len}
	mut runtimes := []f64{len: algos.len}
	for ai, a in algos {
		println('\n###\n### ${a.name}\n###')
		println('\n${a.doc}\n')
		mut weight := 1.0
		for n in 1 .. maxn + 1 {
			sw := time.new_stopwatch()
			len := a.func(n).len
			runtimes[ai] += sw.elapsed().seconds()
			r := f64(len) / f64(longest[n])
			wt := r * r
			println('  For N=${n}: SP length ${len:5} Max: ${longest[n]:5} Weight: ${wt:5.2f}')
			weight *= wt
		}
		weight = 1.0 / math.pow(weight, 1.0 / f64(maxn))
		println('${' ':29} Overall Weight: ${weight:5.2f}')
		weights[ai] = weight
		eprintln('  ${a.name}: ${runtimes[ai]:.1f} seconds')
	}

	println('\n###\n### Algorithms ordered by shortest superpermutations first\n###')
	mut order := [0, 1, 2, 3, 4]
	for i in 1 .. order.len {
		mut j := i
		for j > 0 && weights[order[j]] > weights[order[j - 1]] {
			order[j], order[j - 1] = order[j - 1], order[j]
			j--
		}
	}
	for k in order {
		println('${algos[k].name:12} (${weights[k]:.3f})')
	}

	eprintln('\n###\n### Algorithms ordered by shortest runtime first\n###')
	order = [0, 1, 2, 3, 4]
	for i in 1 .. order.len {
		mut j := i
		for j > 0 && runtimes[order[j]] < runtimes[order[j - 1]] {
			order[j], order[j - 1] = order[j - 1], order[j]
			j--
		}
	}
	for k in order {
		eprintln('${algos[k].name:12} (${runtimes[k]:.3f})')
	}
}
