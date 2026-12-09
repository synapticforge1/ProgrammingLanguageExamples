// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

type rankable interface {
	Len() int
	RankEqual(int, int) bool
}

func StandardRank(d rankable) []float64 {
	r := make([]float64, d.Len())
	var k int
	for i := range r {
		if i == 0 || !d.RankEqual(i, i-1) {
			k = i + 1
		}
		r[i] = float64(k)
	}
	return r
}

func ModifiedRank(d rankable) []float64 {
	r := make([]float64, d.Len())
	for i := range r {
		k := i + 1
		for j := i + 1; j < len(r) && d.RankEqual(i, j); j++ {
			k = j + 1
		}
		r[i] = float64(k)
	}
	return r
}

func DenseRank(d rankable) []float64 {
	r := make([]float64, d.Len())
	var k int
	for i := range r {
		if i == 0 || !d.RankEqual(i, i-1) {
			k++
		}
		r[i] = float64(k)
	}
	return r
}

func OrdinalRank(d rankable) []float64 {
	r := make([]float64, d.Len())
	for i := range r {
		r[i] = float64(i + 1)
	}
	return r
}

func FractionalRank(d rankable) []float64 {
	r := make([]float64, d.Len())
	for i := 0; i < len(r); {
		var j int
		f := float64(i + 1)
		for j = i + 1; j < len(r) && d.RankEqual(i, j); j++ {
			f += float64(j + 1)
		}
		f /= float64(j - i)
		for ; i < j; i++ {
			r[i] = f
		}
	}
	return r
}

type scores []struct {
	score int
	name  string
}

func (s scores) Len() int                { return len(s) }
func (s scores) RankEqual(i, j int) bool { return s[i].score == s[j].score }

// the data is already in best-first order, so the RC sort step is not needed
var data = scores{
	{44, "Solomon"},
	{42, "Jason"},
	{42, "Errol"},
	{41, "Garry"},
	{41, "Bernard"},
	{41, "Barry"},
	{39, "Stephen"},
}

func main() {
	fmt.Println("\nScores to be ranked (best first):")
	for _, d := range data {
		fmt.Printf("        %d %s\n", d.score, d.name)
	}

	show := func(name string, frac bool, fn func(rankable) []float64) {
		fmt.Printf("\n%s:\n", name)
		r := fn(data)
		for i, d := range data {
			if frac {
				fmt.Printf("  %3.1f, [%d, '%s']\n", r[i], d.score, d.name)
			} else {
				fmt.Printf("  %3d, [%d, '%s']\n", int(r[i]), d.score, d.name)
			}
		}
	}

	show("scRank", false, StandardRank)
	show("mcRank", false, ModifiedRank)
	show("dRank", false, DenseRank)
	show("oRank", false, OrdinalRank)
	show("fRank", true, FractionalRank)
}
