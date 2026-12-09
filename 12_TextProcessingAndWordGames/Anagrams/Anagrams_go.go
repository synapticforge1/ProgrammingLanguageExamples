package main

import (
	"fmt"
	"io/ioutil"
	"net/http"
	"sort"
	"strings"
)

func main() {
	resp, err := http.Get("http://wiki.puzzlers.org/pub/wordlists/unixdict.txt")
	if err != nil {
		fmt.Println("Error:", err)
		return
	}
	defer resp.Body.Close()

	body, err := ioutil.ReadAll(resp.Body)
	if err != nil {
		fmt.Println("Error:", err)
		return
	}

	words := strings.Split(string(body), "\n")
	anagram := make(map[string][]string)
	for _, word := range words {
		sortedWord := sortString(word)
		anagram[sortedWord] = append(anagram[sortedWord], word)
	}

	count := 0
	for _, ana := range anagram {
		if len(ana) >= count {
			count = len(ana)
		}
	}

	for _, ana := range anagram {
		if len(ana) >= count {
			fmt.Println(ana)
		}
	}
}

func sortString(s string) string {
	sorted := strings.Split(s, "")
	sort.Strings(sorted)
	return strings.Join(sorted, "")
}
