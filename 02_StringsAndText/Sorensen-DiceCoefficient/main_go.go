// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Transliterated from main_py.py (Rosetta Code has no Go solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"os"
	"sort"
	"strings"
)

// convert a phrase into a count of bigram tokens of its words
func tokenizetext(txt string) (map[string]int, int) {
	tokens := map[string]int{}
	total := 0
	for _, wrd := range strings.Split(strings.ToLower(txt), " ") {
		r := []rune(wrd)
		if len(r) == 1 {
			tokens[wrd]++
			total++
		} else {
			for i := 0; i+1 < len(r); i++ {
				tokens[string(r[i:i+2])]++
				total++
			}
		}
	}
	return tokens, total
}

// Sorenson-Dice similarity of multisets
func sorensonDice(text1, text2 string) float64 {
	bc1, n1 := tokenizetext(text1)
	bc2, n2 := tokenizetext(text2)
	inter := 0
	for k, n := range bc1 {
		inter += min(n, bc2[k])
	}
	return 2 * float64(inter) / float64(n1+n2)
}

type taskValue struct {
	val  float64
	task string
}

func main() {
	data, err := os.ReadFile("rsc/tasklist_sorenson.txt")
	if err != nil {
		panic(err)
	}
	alltasks := strings.Split(string(data), "\n")
	for _, testtext := range []string{"Primordial primes", "Sunkist-Giuliani formula", "Sieve of Euripides", "Chowder numbers"} {
		taskvalues := make([]taskValue, len(alltasks))
		for i, t := range alltasks {
			taskvalues[i] = taskValue{sorensonDice(testtext, t), t}
		}
		// value descending, ties by task text descending
		sort.Slice(taskvalues, func(a, b int) bool {
			if taskvalues[a].val != taskvalues[b].val {
				return taskvalues[a].val > taskvalues[b].val
			}
			return taskvalues[a].task > taskvalues[b].task
		})
		fmt.Printf("\n%s:\n", testtext)
		for _, tv := range taskvalues[:5] {
			fmt.Printf("  %.6f  %s\n", tv.val, tv.task)
		}
	}
}
