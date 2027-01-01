// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D102): the run times go to stderr, as in the other languages.
package main

import "core:fmt"
import "core:math"
import "core:os"
import "core:strings"
import "core:time"

MAXN :: 7

// All arrangements of the first k characters of s by position, in lexicographic index order.
permute :: proc(s: string, k: int, depth: int, used: []bool, cur: []u8, out: ^[dynamic]string) {
	if depth == k {
		append(out, strings.clone(string(cur[:k])))
		return
	}
	for i in 0 ..< k {
		if used[i] {
			continue
		}
		used[i] = true
		cur[depth] = s[i]
		permute(s, k, depth + 1, used, cur, out)
		used[i] = false
	}
}

permutations :: proc(s: string, k: int) -> [dynamic]string {
	out: [dynamic]string
	used: [MAXN]bool
	cur: [MAXN]u8
	permute(s, k, 0, used[:], cur[:], &out)
	return out
}

all_perms :: proc(n: int) -> [dynamic]string {
	alphabet := "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	return permutations(alphabet[:n], n)
}

check :: proc(sp: string, perms: []string) {
	for p in perms {
		if !strings.contains(sp, p) {
			fmt.eprintln("Not every permutation is in the superpermutation")
			os.exit(1)
		}
	}
}

// Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
s_perm0 :: proc(n: int) -> int {
	perms := all_perms(n)
	to_find := make(map[string]bool)
	for p in perms[1:] {
		to_find[p] = true
	}
	sp: [dynamic]u8
	append(&sp, perms[0])
	for len(to_find) > 0 {
		done := false
		for skip := 1; skip < n && !done; skip += 1 {
			last_n := string(sp[len(sp) - n:])
			trials := permutations(last_n, skip)
			for t in trials {
				trial_perm := strings.concatenate({string(sp[len(sp) - (n - skip):]), t})
				if trial_perm in to_find {
					append(&sp, t)
					delete_key(&to_find, trial_perm)
					done = true
					break
				}
			}
		}
	}
	check(string(sp[:]), perms[:])
	return len(sp)
}

// Concatenate all perms, last to first, if not already part of the concatenation.
s_perm1 :: proc(n: int) -> int {
	perms := all_perms(n)
	sp: [dynamic]u8
	for i := len(perms) - 1; i >= 0; i -= 1 {
		if !strings.contains(string(sp[:]), perms[i]) {
			append(&sp, perms[i])
		}
	}
	check(string(sp[:]), perms[:])
	return len(sp)
}

// Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
s_perm2 :: proc(n: int) -> int {
	perms := all_perms(n)
	sp: [dynamic]u8
	lo := 0
	hi := len(perms) - 1
	for lo <= hi {
		nxt := perms[lo]
		lo += 1
		if !strings.contains(string(sp[:]), nxt) {
			append(&sp, nxt)
		}
		if lo <= hi {
			nxt = perms[hi]
			hi -= 1
			if !strings.contains(string(sp[:]), nxt) {
				append(&sp, nxt)
			}
		}
	}
	check(string(sp[:]), perms[:])
	return len(sp)
}

// First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
s_perm3 :: proc(n: int, sign: int) -> int {
	perms := all_perms(n)
	taken := make([]bool, len(perms))
	sp: [dynamic]u8
	for _ in 0 ..< len(perms) {
		start := 0 if len(sp) < n else len(sp) - n
		last_n := sp[start:]
		best := -1
		best_val := -1000000
		for p, i in perms {
			if taken[i] {
				continue
			}
			score := 0
			for j in 0 ..< min(n, len(last_n)) {
				if p[j] == last_n[j] {
					score += 1
				}
			}
			if sign * score > best_val {
				best_val = sign * score
				best = i
			}
		}
		taken[best] = true
		if !strings.contains(string(sp[:]), perms[best]) {
			append(&sp, perms[best])
		}
	}
	check(string(sp[:]), perms[:])
	return len(sp)
}

s_perm3_max :: proc(n: int) -> int {return s_perm3(n, 1)}
s_perm3_min :: proc(n: int) -> int {return s_perm3(n, -1)}

Algo :: struct {
	name: string,
	doc:  string,
	func: proc(n: int) -> int,
}

main :: proc() {
	algos := [?]Algo {
		{"s_perm0", "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", s_perm0},
		{"s_perm1", "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", s_perm1},
		{"s_perm2", "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", s_perm2},
		{"s_perm3_max", "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", s_perm3_max},
		{"s_perm3_min", "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", s_perm3_min},
	}
	longest: [MAXN + 1]int
	f := 1
	for n in 0 ..= MAXN {
		if n > 0 {
			f *= n
		}
		longest[n] = f * n
	}
	weight: [len(algos)]f64
	runtime: [len(algos)]f64

	fmt.println("Generate a short Superpermutation of n characters A... as a string using various algorithms.")
	for algo, a in algos {
		fmt.printf("\n###\n### %s\n###\n", algo.name)
		fmt.printf("\n%s\n\n", algo.doc)
		weight[a] = 1.0
		for n in 1 ..= MAXN {
			start := time.tick_now()
			length := algo.func(n)
			runtime[a] += time.duration_seconds(time.tick_since(start))
			r := f64(length) / f64(longest[n])
			wt := r * r
			fmt.printf("  For N=%d: SP length %5d Max: %5d Weight: %5.2f\n", n, length, longest[n], wt)
			weight[a] *= wt
		}
		weight[a] = 1.0 / math.pow(weight[a], 1.0 / MAXN)
		fmt.printf("%29s Overall Weight: %5.2f\n", "", weight[a])
		fmt.eprintf("  %s: %.1f seconds\n", algo.name, runtime[a])
	}

	fmt.println("\n###\n### Algorithms ordered by shortest superpermutations first\n###")
	order := [?]int{0, 1, 2, 3, 4}
	for i in 1 ..< len(order) {
		for j := i; j > 0 && weight[order[j]] > weight[order[j - 1]]; j -= 1 {
			order[j], order[j - 1] = order[j - 1], order[j]
		}
	}
	for i in order {
		fmt.printf("%12s (%.3f)\n", algos[i].name, weight[i])
	}

	fmt.eprintln("\n###\n### Algorithms ordered by shortest runtime first\n###")
	order = {0, 1, 2, 3, 4}
	for i in 1 ..< len(order) {
		for j := i; j > 0 && runtime[order[j]] < runtime[order[j - 1]]; j -= 1 {
			order[j], order[j - 1] = order[j - 1], order[j]
		}
	}
	for i in order {
		fmt.eprintf("%12s (%.3f)\n", algos[i].name, runtime[i])
	}
}
