// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data (letters, digits and underscore as words; ties in first-seen order). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"log"
	"os"
	"regexp"
	"sort"
	"strings"
)

type keyval struct {
	key   string
	val   int
	first int
}

func main() {
	reg := regexp.MustCompile(`[\p{L}\p{N}_]+`)
	bs, err := os.ReadFile("rsc/les_mis_135-0.txt")
	if err != nil {
		log.Fatal(err)
	}
	text := strings.ToLower(string(bs))
	matches := reg.FindAllString(text, -1)
	index := make(map[string]int)
	var keyvals []keyval
	for _, match := range matches {
		if i, ok := index[match]; ok {
			keyvals[i].val++
		} else {
			index[match] = len(keyvals)
			keyvals = append(keyvals, keyval{match, 1, len(keyvals)})
		}
	}
	sort.Slice(keyvals, func(i, j int) bool {
		if keyvals[i].val != keyvals[j].val {
			return keyvals[i].val > keyvals[j].val
		}
		return keyvals[i].first < keyvals[j].first
	})
	fmt.Printf("%10s %6s\n", "WORD", "COUNT")
	for rank := 1; rank <= 10; rank++ {
		fmt.Printf("%10s %6d\n", keyvals[rank-1].key, keyvals[rank-1].val)
	}
}
