package main

import (
	"fmt"
	"sort"
	"strings"
)

const STX = '\002'
const ETX = '\003'

func compareStrings(a, b string) bool {
	return a < b
}

func bwt(s string) (string, error) {
	if strings.ContainsRune(s, STX) || strings.ContainsRune(s, ETX) {
		return "", fmt.Errorf("string can't contain STX or ETX")
	}
	ss := string(STX) + s + string(ETX)
	lenSS := len(ss)
	table := make([]string, lenSS)
	for i := range ss {
		table[i] = ss[i:] + ss[:i]
	}
	sort.SliceStable(table, func(i, j int) bool {
		return compareStrings(table[i], table[j])
	})
	r := make([]rune, lenSS)
	for i := range table {
		r[i] = rune(table[i][lenSS-1])
	}
	return string(r), nil
}

func ibwt(r string) string {
	lenR := len(r)
	table := make([]string, lenR)
	for i := range table {
		table[i] = ""
	}
	for i := 0; i < lenR; i++ {
		for j := range table {
			table[j] = string(r[j]) + table[j]
		}
		sort.SliceStable(table, func(i, j int) bool {
			return compareStrings(table[i], table[j])
		})
	}
	for i := range table {
		if table[i][lenR-1] == ETX {
			return table[i][1 : lenR-1]
		}
	}
	return ""
}

func makePrintable(s string) string {
	t := strings.ReplaceAll(s, string(STX), "^")
	t = strings.ReplaceAll(t, string(ETX), "|")
	return t
}

func main() {
	tests := []string{
		"banana",
		"appellee",
		"dogwood",
		"TO BE OR NOT TO BE OR WANT TO BE OR NOT?",
		"SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES",
		string(STX) + "ABC" + string(ETX),
	}
	for _, test := range tests {
		t := makePrintable(test)
		fmt.Println(t)
		fmt.Print(" --> ")
		r, err := bwt(test)
		if err != nil {
			fmt.Println("ERROR:", err)
		} else {
			t = makePrintable(r)
			fmt.Println(t)
		}
		s := ibwt(r)
		t = makePrintable(s)
		fmt.Printf(" --> %s\n\n", t)
	}
}
