// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Transliterated from main_py.py (the Rosetta Code Go solution implements a different algorithm). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D102): the run times go to stderr, as in the other languages.
package main

import (
	"fmt"
	"math"
	"os"
	"sort"
	"strings"
	"time"
)

const maxN = 7

// All arrangements of the characters of s by position, in lexicographic index order (like itertools.permutations).
func permutations(s string) []string {
	var out []string
	used := make([]bool, len(s))
	cur := make([]byte, 0, len(s))
	var rec func()
	rec = func() {
		if len(cur) == len(s) {
			out = append(out, string(cur))
			return
		}
		for i := 0; i < len(s); i++ {
			if used[i] {
				continue
			}
			used[i] = true
			cur = append(cur, s[i])
			rec()
			cur = cur[:len(cur)-1]
			used[i] = false
		}
	}
	rec()
	return out
}

func allChars(n int) string { return "ABCDEFGHIJKLMNOPQRSTUVWXYZ"[:n] }

func check(sp string, allperms []string) {
	for _, p := range allperms {
		if !strings.Contains(sp, p) {
			fmt.Fprintln(os.Stderr, "Not every permutation is in the superpermutation")
			os.Exit(1)
		}
	}
}

// Greedy: add another char (or two, or three, ...) until an unseen perm is formed in the last n chars.
func sPerm0(n int) string {
	allperms := permutations(allChars(n))
	sp := allperms[0]
	tofind := map[string]bool{}
	for _, p := range allperms[1:] {
		tofind[p] = true
	}
	for len(tofind) > 0 {
		done := false
		for skip := 1; skip < n && !done; skip++ {
			tail := sp[len(sp)-n:][:skip]
			for _, trialAdd := range permutations(tail) {
				trialPerm := (sp + trialAdd)[len(sp)+len(trialAdd)-n:]
				if tofind[trialPerm] {
					sp += trialAdd
					delete(tofind, trialPerm)
					done = true
					break
				}
			}
		}
		if !done {
			fmt.Fprintln(os.Stderr, "no progress")
			os.Exit(1)
		}
	}
	check(sp, allperms)
	return sp
}

// Concatenate all perms, last to first, if not already part of the concatenation.
func sPerm1(n int) string {
	allperms := permutations(allChars(n))
	sort.Strings(allperms)
	var sp string
	for i := len(allperms) - 1; i >= 0; i-- {
		if !strings.Contains(sp, allperms[i]) {
			sp += allperms[i]
		}
	}
	check(sp, allperms)
	return sp
}

// Concatenate all perms first-last-nextfirst-nextlast... if not already part of the concatenation.
func sPerm2(n int) string {
	allperms := permutations(allChars(n))
	sort.Strings(allperms)
	var sp string
	lo, hi := 0, len(allperms) // perms[lo:hi] remain
	for lo < hi {
		a := allperms[lo]
		lo++
		if !strings.Contains(sp, a) {
			sp += a
		}
		if lo < hi {
			hi--
			b := allperms[hi]
			if !strings.Contains(sp, b) {
				sp += b
			}
		}
	}
	check(sp, allperms)
	return sp
}

// First perm, then the one with the most (sign 1) or least (sign -1) chars in the same position as the last n chars.
func sPerm3(n, sign int) string {
	allperms := permutations(allChars(n))
	sort.Strings(allperms)
	perms := append([]string(nil), allperms...)
	var sp string
	for len(perms) > 0 {
		lastn := sp
		if len(sp) >= n {
			lastn = sp[len(sp)-n:]
		}
		best, bestVal := 0, math.MinInt
		for i, p := range perms {
			score := 0
			for j := 0; j < len(p) && j < len(lastn); j++ {
				if p[j] == lastn[j] {
					score++
				}
			}
			if sign*score > bestVal {
				bestVal, best = sign*score, i
			}
		}
		nxt := perms[best]
		perms = append(perms[:best], perms[best+1:]...)
		if !strings.Contains(sp, nxt) {
			sp += nxt
		}
	}
	check(sp, allperms)
	return sp
}

func sPerm3Max(n int) string { return sPerm3(n, 1) }
func sPerm3Min(n int) string { return sPerm3(n, -1) }

type algo struct {
	name string
	doc  string
	fn   func(int) string
}

func main() {
	algos := []algo{
		{"s_perm0", "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", sPerm0},
		{"s_perm1", "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", sPerm1},
		{"s_perm2", "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", sPerm2},
		{"s_perm3_max", "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", sPerm3Max},
		{"s_perm3_min", "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", sPerm3Min},
	}
	longest := make([]int, maxN+1)
	f := 1
	for n := 0; n <= maxN; n++ {
		if n > 0 {
			f *= n
		}
		longest[n] = f * n
	}

	fmt.Println("Generate a short Superpermutation of n characters A... as a string using various algorithms.")
	weights := map[string]float64{}
	runtimes := map[string]time.Duration{}
	for _, a := range algos {
		fmt.Printf("\n###\n### %s\n###\n", a.name)
		fmt.Printf("\n%s\n\n", a.doc)
		weight := 1.0
		for n := 1; n <= maxN; n++ {
			start := time.Now()
			l := len(a.fn(n))
			runtimes[a.name] += time.Since(start)
			r := float64(l) / float64(longest[n])
			wt := r * r
			fmt.Printf("  For N=%d: SP length %5d Max: %5d Weight: %5.2f\n", n, l, longest[n], wt)
			weight *= wt
		}
		weight = 1 / math.Pow(weight, 1.0/maxN)
		fmt.Printf("%*s Overall Weight: %5.2f\n", 29, "", weight)
		weights[a.name] = weight
		fmt.Fprintf(os.Stderr, "  %s: %.1f seconds\n", a.name, runtimes[a.name].Seconds())
	}

	fmt.Println("\n###\n### Algorithms ordered by shortest superpermutations first\n###")
	sort.SliceStable(algos, func(i, j int) bool { return weights[algos[i].name] > weights[algos[j].name] })
	for _, a := range algos {
		fmt.Printf("%12s (%.3f)\n", a.name, weights[a.name])
	}

	fmt.Fprintln(os.Stderr, "\n###\n### Algorithms ordered by shortest runtime first\n###")
	sort.SliceStable(algos, func(i, j int) bool { return runtimes[algos[i].name] < runtimes[algos[j].name] })
	for _, a := range algos {
		fmt.Fprintf(os.Stderr, "%12s (%.3f)\n", a.name, runtimes[a.name].Seconds())
	}
}
