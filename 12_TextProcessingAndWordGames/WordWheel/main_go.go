// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"bytes"
	"fmt"
	"log"
	"os"
	"sort"
	"strings"
)

func main() {
	b, err := os.ReadFile("rsc/unixdict.txt")
	if err != nil {
		log.Fatal("Error reading file")
	}
	letters := "deegklnow"
	wordsAll := bytes.Split(b, []byte{'\n'})
	// get rid of words under 3 letters or over 9 letters
	var words [][]byte
	for _, word := range wordsAll {
		word = bytes.TrimSpace(word)
		le := len(word)
		if le > 2 && le < 10 {
			words = append(words, word)
		}
	}
	var found []string
	for _, word := range words {
		le := len(word)
		if bytes.IndexByte(word, 'k') >= 0 {
			lets := letters
			ok := true
			for i := 0; i < le; i++ {
				c := word[i]
				ix := sort.Search(len(lets), func(i int) bool { return lets[i] >= c })
				if ix < len(lets) && lets[ix] == c {
					lets = lets[0:ix] + lets[ix+1:]
				} else {
					ok = false
					break
				}
			}
			if ok {
				found = append(found, string(word))
			}
		}
	}
	fmt.Printf("Found %d words:\n", len(found))
	fmt.Println(strings.Join(found, "\n"))
}
