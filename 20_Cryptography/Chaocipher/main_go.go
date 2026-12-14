// Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
	"unicode/utf8"
)

type Mode int

const (
	Encrypt Mode = iota
	Decrypt
)

const (
	lAlphabet = "HXUCZVAMDSLKPEFJRIGTWOBNYQ"
	rAlphabet = "PTLNBQDEOYSFAVZKGJRIHWXUMC"
)

func Chao(text string, mode Mode, showSteps bool) string {
	len := len(text)
	if utf8.RuneCountInString(text) != len {
		fmt.Println("Text contains non-ASCII characters")
		return ""
	}
	left := lAlphabet
	right := rAlphabet
	eText := make([]byte, len)
	temp := make([]byte, 26)

	if showSteps {
		fmt.Println("======================================================")
		fmt.Println("          left:                     right: ")
		fmt.Println("======================================================")
		fmt.Println(left, right)
		fmt.Println()
	}
	for i := 0; i < len; i++ {
		var index int
		if mode == Encrypt {
			index = strings.IndexByte(right, text[i])
			eText[i] = left[index]
		} else {
			index = strings.IndexByte(left, text[i])
			eText[i] = right[index]
		}

		// permute left
		for j := index; j < 26; j++ {
			temp[j-index] = left[j]
		}
		for j := 0; j < index; j++ {
			temp[26-index+j] = left[j]
		}
		store := temp[1]
		for j := 2; j < 14; j++ {
			temp[j-1] = temp[j]
		}
		temp[13] = store
		left = string(temp[:])

		// permute right

		for j := index; j < 26; j++ {
			temp[j-index] = right[j]
		}
		for j := 0; j < index; j++ {
			temp[26-index+j] = right[j]
		}
		store = temp[0]
		for j := 1; j < 26; j++ {
			temp[j-1] = temp[j]
		}
		temp[25] = store
		store = temp[2]
		for j := 3; j < 14; j++ {
			temp[j-1] = temp[j]
		}
		temp[13] = store
		right = string(temp[:])

		if showSteps {
			fmt.Println(left, right)
		}
	}

	return string(eText[:])
}

func main() {
	plainText := "WELLDONEISBETTERTHANWELLSAID"
	fmt.Println("L:", lAlphabet)
	fmt.Println("R:", rAlphabet)
	fmt.Println("I:", plainText)
	cipherText := Chao(plainText, Encrypt, false)
	fmt.Println("O:", cipherText)
	fmt.Println()
	Chao(plainText, Encrypt, true)
	plainText2 := Chao(cipherText, Decrypt, false)
	fmt.Println()
	fmt.Println("D:", plainText2)
}
