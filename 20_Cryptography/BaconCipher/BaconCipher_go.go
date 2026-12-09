package main

import (
	"fmt"
	"strings"
)

var codes = map[rune]string{
	'a': "AAAAA", 'b': "AAAAB", 'c': "AAABA", 'd': "AAABB", 'e': "AABAA",
	'f': "AABAB", 'g': "AABBA", 'h': "AABBB", 'i': "ABAAA", 'j': "ABAAB",
	'k': "ABABA", 'l': "ABABB", 'm': "ABBAA", 'n': "ABBAB", 'o': "ABBBA",
	'p': "ABBBB", 'q': "BAAAA", 'r': "BAAAB", 's': "BAABA", 't': "BAABB",
	'u': "BABAA", 'v': "BABAB", 'w': "BABBA", 'x': "BABBB", 'y': "BBAAA",
	'z': "BBAAB", ' ': "BBBAA", // use ' ' to denote any non-letter
}

func encode(plainText, message string) string {
	pt := strings.ToLower(plainText)
	var sb strings.Builder
	for _, c := range pt {
		if 'a' <= c && c <= 'z' {
			sb.WriteString(codes[c])
		} else {
			sb.WriteString(codes[' '])
		}
	}
	et := sb.String()
	mg := strings.ToLower(message) // 'A's to be in lower case, 'B's in upper case
	sb.Reset()
	count := 0
	for _, c := range mg {
		if 'a' <= c && c <= 'z' {
			if et[count] == 'A' {
				sb.WriteRune(c)
			} else {
				sb.WriteRune(rune(c - 32)) // upper case equivalent
			}
			count++
			if count == len(et) {
				break
			}
		} else {
			sb.WriteRune(c)
		}
	}
	return sb.String()
}

func decode(message string) string {
	var sb strings.Builder
	for _, c := range message {
		if 'a' <= c && c <= 'z' {
			sb.WriteRune('A')
		} else if 'A' <= c && c <= 'Z' {
			sb.WriteRune('B')
		}
	}
	et := sb.String()
	sb.Reset()
	for i := 0; i < len(et); i += 5 {
		quintet := et[i : i+5]
		for key, value := range codes {
			if value == quintet {
				sb.WriteRune(key)
				break
			}
		}
	}
	return sb.String()
}

func main() {
	plainText := "the quick brown fox jumps over the lazy dog"
	message := "bacon's cipher is a method of steganography created by francis bacon. " +
		"this task is to implement a program for encryption and decryption of " +
		"plaintext using the simple alphabet of the baconian cipher or some " +
		"other kind of representation of this alphabet (make anything signify anything). " +
		"the baconian alphabet may optionally be extended to encode all lower " +
		"case characters individually and/or adding a few punctuation characters " +
		"such as the space."
	cipherText := encode(plainText, message)
	fmt.Printf("Cipher text ->\n%s\n", cipherText)
	decodedText := decode(cipherText)
	fmt.Printf("\nHidden text ->\n%s\n", decodedText)
}
