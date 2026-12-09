package main

import (
	"bufio"
	"fmt"
	"os"
	"sort"
	"strings"
)

func main() {
	file, err := os.Open("unixdict.txt")
	if err != nil {
		panic(err)
	}
	defer file.Close()

	scanner := bufio.NewScanner(file)
	words := make([]string, 0)
	for scanner.Scan() {
		words = append(words, scanner.Text())
	}

	isograms := make(map[int][]string)
	for _, word := range words {
		charCounts := make(map[rune]int)
		for _, char := range strings.ToLower(word) {
			charCounts[char]++
		}

		if len(charCounts) == len(word) { // heterogram
			isograms[1] = append(isograms[1], word)
		} else {
			allEqual := true
			var firstCount int
			for _, count := range charCounts {
				if firstCount == 0 {
					firstCount = count
				} else if firstCount != count {
					allEqual = false
					break
				}
			}
			if allEqual {
				isograms[firstCount] = append(isograms[firstCount], word)
			}
		}
	}

	for k, v := range isograms {
		sort.Slice(v, func(i, j int) bool {
			if len(v[i]) == len(v[j]) {
				return v[i] < v[j]
			}
			return len(v[i]) > len(v[j])
		})
		isograms[k] = v
	}

	keys := make([]int, 0, len(isograms))
	for k := range isograms {
		keys = append(keys, k)
	}
	sort.Sort(sort.Reverse(sort.IntSlice(keys)))

	for _, k := range keys {
		if k > 1 {
			fmt.Printf("(%d) %d-isograms: %v \n", len(isograms[k]), k, isograms[k])
		}
	}

	minChars := 10
	largeHeterograms := make([]string, 0)
	for _, word := range isograms[1] {
		if len(word) > minChars {
			largeHeterograms = append(largeHeterograms, word)
		}
	}

	fmt.Printf("\n(%d) heterograms with more than %d chars:\n", len(largeHeterograms), minChars)
	for _, word := range largeHeterograms {
		fmt.Println(word)
	}
}
