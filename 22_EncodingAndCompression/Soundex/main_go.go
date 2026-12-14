// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data (the first letter now seeds lastCode). See ATTRIBUTION.md.
package main

import (
	"errors"
	"fmt"
	"strings"
	"unicode"
)

var code = []byte("01230127022455012623017202")

func soundex(s string) (string, error) {
	var sx [4]byte
	var sxi int
	var cx, lastCode byte
	for i, c := range s {
		switch {
		case !unicode.IsLetter(c):
			if c < ' ' || c == 127 {
				return "", errors.New("ASCII control characters disallowed")
			}
			if i == 0 {
				return "", errors.New("initial character must be a letter")
			}
			lastCode = '0'
			continue
		case c >= 'A' && c <= 'Z':
			cx = byte(c - 'A')
		case c >= 'a' && c <= 'z':
			cx = byte(c - 'a')
		default:
			return "", errors.New("non-ASCII letters unsupported")
		}
		// cx is valid letter index at this point
		if i == 0 {
			sx[0] = cx + 'A'
			sxi = 1
			lastCode = code[cx] // the first letter, though not coded, can still affect the next one (Lloyd, Pfister)
			continue
		}
		switch x := code[cx]; x {
		case '7', lastCode:
		case '0':
			lastCode = '0'
		default:
			sx[sxi] = x
			if sxi == 3 {
				return string(sx[:]), nil
			}
			sxi++
			lastCode = x
		}
	}
	if sxi == 0 {
		return "", errors.New("no letters present")
	}
	for ; sxi < 4; sxi++ {
		sx[sxi] = '0'
	}
	return string(sx[:]), nil
}

func main() {
	pairs := [][2]string{
		{"Ashcraft", "A261"}, {"Ashcroft", "A261"}, {"Gauss", "G200"}, {"Ghosh", "G200"},
		{"Hilbert", "H416"}, {"Heilbronn", "H416"}, {"Lee", "L000"}, {"Lloyd", "L300"},
		{"Moses", "M220"}, {"Pfister", "P236"}, {"Robert", "R163"}, {"Rupert", "R163"},
		{"Rubin", "R150"}, {"Tymczak", "T522"}, {"Soundex", "S532"}, {"Example", "E251"},
	}
	for _, p := range pairs {
		x, err := soundex(p[0])
		if err != nil {
			fmt.Printf("%q fail. %s\n", p[0], err)
			continue
		}
		fmt.Printf("%s -> %s -> %t\n", p[0]+strings.Repeat(" ", 9-len(p[0])), p[1], x == p[1])
	}
}
