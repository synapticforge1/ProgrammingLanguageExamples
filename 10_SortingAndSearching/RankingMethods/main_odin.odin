// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Entry :: struct {
	score: int,
	name:  string,
}

// Index of the last entry that ties with entry n.
tie_end :: proc(list: []Entry, n: int) -> int {
	end := n
	for end + 1 < len(list) && list[end + 1].score == list[n].score {
		end += 1
	}
	return end
}

// Standard competition ranking (1224)
standard_rank :: proc(list: []Entry) -> []f64 {
	r := make([]f64, len(list))
	k := 0
	for i in 0 ..< len(list) {
		if i == 0 || list[i].score != list[i - 1].score {
			k = i + 1
		}
		r[i] = f64(k)
	}
	return r
}

// Modified competition ranking (1334)
modified_rank :: proc(list: []Entry) -> []f64 {
	r := make([]f64, len(list))
	for i in 0 ..< len(list) {
		r[i] = f64(tie_end(list, i) + 1)
	}
	return r
}

// Dense ranking (1223)
dense_rank :: proc(list: []Entry) -> []f64 {
	r := make([]f64, len(list))
	k := 0
	for i in 0 ..< len(list) {
		if i == 0 || list[i].score != list[i - 1].score {
			k += 1
		}
		r[i] = f64(k)
	}
	return r
}

// Ordinal ranking (1234)
ordinal_rank :: proc(list: []Entry) -> []f64 {
	r := make([]f64, len(list))
	for i in 0 ..< len(list) {
		r[i] = f64(i + 1)
	}
	return r
}

// Fractional ranking (1, 2.5, 2.5, 5)
fractional_rank :: proc(list: []Entry) -> []f64 {
	r := make([]f64, len(list))
	n := 0
	for n < len(list) {
		end := tie_end(list, n)
		mean := f64(n + end) / 2.0 + 1.0
		for k in n ..= end {
			r[k] = mean
		}
		n = end + 1
	}
	return r
}

show :: proc(title: string, list: []Entry, ranks: []f64, fractional: bool) {
	fmt.printf("\n%s:\n", title)
	for e, i in list {
		if fractional {
			fmt.printf("  %3.1f, [%d, '%s']\n", ranks[i], e.score, e.name)
		} else {
			fmt.printf("  %3d, [%d, '%s']\n", int(ranks[i]), e.score, e.name)
		}
	}
}

main :: proc() {
	list := []Entry{
		{44, "Solomon"}, {42, "Jason"}, {42, "Errol"}, {41, "Garry"},
		{41, "Bernard"}, {41, "Barry"}, {39, "Stephen"},
	}

	fmt.println("\nScores to be ranked (best first):")
	for e in list {
		fmt.printf("        %d %s\n", e.score, e.name)
	}

	show("scRank", list, standard_rank(list), false)
	show("mcRank", list, modified_rank(list), false)
	show("dRank", list, dense_rank(list), false)
	show("oRank", list, ordinal_rank(list), false)
	show("fRank", list, fractional_rank(list), true)
}
