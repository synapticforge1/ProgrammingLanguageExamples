// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Transliterated from main_py.py (Rosetta Code has no Go solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import (
	"bufio"
	"fmt"
	"os"
	"sort"
	"strings"
)

// isogramLevel returns n when every character of the word is used exactly n times, else 0.
func isogramLevel(word string) int {
	counts := map[rune]int{}
	for _, ch := range strings.ToLower(word) {
		counts[ch]++
	}
	n := 0
	for _, c := range counts {
		if n == 0 {
			n = c
		} else if c != n {
			return 0
		}
	}
	return n
}

func pyList(v []string) string {
	parts := make([]string, len(v))
	for i, w := range v {
		parts[i] = "'" + w + "'"
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

func main() {
	file, err := os.Open("rsc/unixdict.txt")
	if err != nil {
		panic(err)
	}
	defer file.Close()

	isograms := map[int][]string{}
	scanner := bufio.NewScanner(file)
	for scanner.Scan() {
		word := strings.TrimSpace(scanner.Text())
		if n := isogramLevel(word); n > 0 {
			isograms[n] = append(isograms[n], word)
		}
	}

	// Longest first, then alphabetical
	for _, v := range isograms {
		sort.Slice(v, func(i, j int) bool {
			if len(v[i]) == len(v[j]) {
				return v[i] < v[j]
			}
			return len(v[i]) > len(v[j])
		})
	}

	keys := make([]int, 0, len(isograms))
	for k := range isograms {
		keys = append(keys, k)
	}
	sort.Sort(sort.Reverse(sort.IntSlice(keys)))

	for _, k := range keys {
		if k > 1 {
			fmt.Printf("(%d) %d-isograms: %s\n", len(isograms[k]), k, pyList(isograms[k]))
		}
	}

	minChars := 10
	large := []string{}
	for _, word := range isograms[1] {
		if len(word) > minChars {
			large = append(large, word)
		}
	}
	fmt.Printf("\n(%d) heterograms with more than %d chars:\n", len(large), minChars)
	fmt.Println(pyList(large))
}
