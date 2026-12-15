// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
	"unicode"
)

func swapcase(s string) string {
	return strings.Map(func(r rune) rune {
		if unicode.IsUpper(r) {
			return unicode.ToLower(r)
		}
		return unicode.ToUpper(r)
	}, s)
}

func capitalize(s string) string {
	if s == "" {
		return s
	}
	return strings.ToUpper(s[:1]) + strings.ToLower(s[1:])
}

// like Python's str.title(): a letter after a non-letter starts a word
func title(s string) string {
	prevAlpha := false
	return strings.Map(func(r rune) rune {
		a := unicode.IsLetter(r)
		out := r
		if a {
			if prevAlpha {
				out = unicode.ToLower(r)
			} else {
				out = unicode.ToUpper(r)
			}
		}
		prevAlpha = a
		return out
	}, s)
}

// like Python's string.capwords(): capitalize each space-separated word
func capwords(s string) string {
	words := strings.Split(s, " ")
	for i, w := range words {
		words[i] = capitalize(w)
	}
	return strings.Join(words, " ")
}

func main() {
	s := "alphaBETA"
	fmt.Println(strings.ToUpper(s))
	fmt.Println(strings.ToLower(s))
	fmt.Println(swapcase(s))
	fmt.Println(capitalize("fOo bAR"))
	fmt.Println(title("fOo bAR"))
	fmt.Println(capwords("fOo bAR"))
	fmt.Println(title("foo's bar"))
	fmt.Println(capwords("foo's bar"))
}
