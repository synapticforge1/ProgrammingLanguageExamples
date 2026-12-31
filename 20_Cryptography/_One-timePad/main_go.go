// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"os"
	"strings"
)

const (
	padName  = "rsc/pad.1tp"      // the task's Wikipedia example pad (never changed)
	copyName = "otp_demo.1tp" // temporary working copy, deleted at the end
	message  = "SEND MORE MONEY TO THE OLD MILL AT NOON"
)

// letters keeps only the letters A-Z (whitespace and the '-' used mark are ignored).
func letters(s string) string {
	var sb strings.Builder
	for _, c := range strings.ToUpper(s) {
		if c >= 'A' && c <= 'Z' {
			sb.WriteRune(c)
		}
	}
	return sb.String()
}

// shift is Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
func shift(text, key string, sign int) string {
	out := make([]byte, len(text))
	for i := 0; i < len(text); i++ {
		out[i] = byte((int(text[i])-65+sign*(int(key[i])-65)+26)%26 + 65)
	}
	return string(out)
}

func readLines(name string) []string {
	data, err := os.ReadFile(name)
	if err != nil {
		panic(err)
	}
	s := strings.TrimSuffix(string(data), "\n")
	return strings.Split(s, "\n")
}

func writeLines(name string, lines []string) {
	if err := os.WriteFile(name, []byte(strings.Join(lines, "\n")+"\n"), 0644); err != nil {
		panic(err)
	}
}

// useKey uses the next unused pad line: it returns the index and marks the line used with '-'.
func useKey(lines []string) int {
	for i, line := range lines {
		if strings.HasPrefix(line, " ") {
			lines[i] = "-" + line[1:]
			return i
		}
	}
	panic("pad is all used up")
}

func main() {
	data, err := os.ReadFile(padName)
	if err != nil {
		panic(err)
	}
	if err := os.WriteFile(copyName, data, 0644); err != nil {
		panic(err)
	}
	lines := readLines(copyName)
	used := 0
	for _, l := range lines {
		if strings.HasPrefix(l, "-") {
			used++
		}
	}
	fmt.Printf("Pad copy %s: %d lines, %d used\n", copyName, len(lines), used)

	plain := letters(message)
	fmt.Printf("Message    : %s\n", message)
	fmt.Printf("Plaintext  : %s\n", plain)

	idx := useKey(lines)
	key := letters(lines[idx])[:len(plain)]
	fmt.Printf("Pad line   : %d\n", idx+1)
	fmt.Printf("Key letters: %s\n", key)
	cipher := shift(plain, key, 1)
	fmt.Printf("Ciphertext : %s\n", cipher)
	writeLines(copyName, lines)

	fmt.Println("Pad copy after encryption:")
	for _, line := range readLines(copyName) {
		fmt.Println(strings.TrimRight(line, " "))
	}

	// The receiver's side: the same pad line, now marked used, decrypts the message.
	lines = readLines(copyName)
	key = letters(lines[idx])[:len(cipher)]
	fmt.Printf("Decrypted  : %s\n", shift(cipher, key, -1))

	if err := os.Remove(copyName); err != nil {
		panic(err)
	}
	fmt.Println("Pad copy deleted.")
}
