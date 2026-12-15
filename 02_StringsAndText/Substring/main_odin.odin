// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

main :: proc() {
	s := "abcdefgh"
	n, m := 2, 3
	// starting from n=2 characters in and m=3 in length;
	fmt.println(s[n-1:n+m-1])
	// starting from n characters in, up to the end of the string;
	fmt.println(s[n-1:])
	// whole string minus last character;
	fmt.println(s[:len(s)-1])
	// starting from a known character 'd' within the string and of m length;
	indx := strings.index_byte(s, 'd')
	fmt.println(s[indx:indx+m])
	// starting from a known substring "cd" within the string and of m length.
	indx = strings.index(s, "cd")
	fmt.println(s[indx:indx+m])
}
