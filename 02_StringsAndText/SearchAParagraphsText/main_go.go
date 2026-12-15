// Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
// Transliterated from main_py.py (Rosetta Code has no Go solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"os"
	"strings"
)

func main() {
	data, err := os.ReadFile("rsc/Traceback.txt")
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	rawText := strings.ReplaceAll(string(data), "\r\n", "\n")
	for _, p := range strings.Split(rawText, "\n\n") {
		if strings.Contains(p, "SystemError") {
			index := strings.Index(p, "Traceback (most recent call last):")
			if index != -1 {
				fmt.Println(p[index:])
				fmt.Println("----------------")
			}
		}
	}
}
