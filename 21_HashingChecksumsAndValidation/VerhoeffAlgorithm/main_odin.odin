// Rosetta Code: Verhoeff algorithm - https://rosettacode.org/wiki/Verhoeff_algorithm
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

D := [10][10]int{
	{0, 1, 2, 3, 4, 5, 6, 7, 8, 9}, {1, 2, 3, 4, 0, 6, 7, 8, 9, 5},
	{2, 3, 4, 0, 1, 7, 8, 9, 5, 6}, {3, 4, 0, 1, 2, 8, 9, 5, 6, 7},
	{4, 0, 1, 2, 3, 9, 5, 6, 7, 8}, {5, 9, 8, 7, 6, 0, 4, 3, 2, 1},
	{6, 5, 9, 8, 7, 1, 0, 4, 3, 2}, {7, 6, 5, 9, 8, 2, 1, 0, 4, 3},
	{8, 7, 6, 5, 9, 3, 2, 1, 0, 4}, {9, 8, 7, 6, 5, 4, 3, 2, 1, 0},
}

INV := [10]int{0, 4, 3, 2, 1, 5, 6, 7, 8, 9}

P := [8][10]int{
	{0, 1, 2, 3, 4, 5, 6, 7, 8, 9}, {1, 5, 7, 6, 2, 8, 3, 0, 9, 4},
	{5, 8, 0, 3, 7, 9, 6, 1, 4, 2}, {8, 9, 1, 6, 0, 4, 3, 5, 2, 7},
	{9, 4, 5, 3, 1, 2, 6, 8, 7, 0}, {4, 2, 8, 6, 5, 7, 3, 9, 0, 1},
	{2, 7, 9, 3, 8, 0, 6, 4, 1, 5}, {7, 0, 4, 6, 9, 1, 3, 2, 5, 8},
}

verhoeff :: proc(s: string, validate: bool, verbose: bool) -> int {
	if verbose {
		t := "Validation" if validate else "Check digit"
		fmt.printf("\n%s calculations for %s:\n\n", t, s)
		fmt.println(" i  ni  p[i,ni]   c")
		fmt.println("------------------")
	}
	length := len(s)
	if validate {
		length -= 1
	}
	c := 0
	for i := length; i >= 0; i -= 1 {
		ni := 0 if (i == length && !validate) else int(s[i] - '0')
		assert(ni >= 0 && ni < 10)
		pi := P[(length - i) % 8][ni]
		c = D[c][pi]
		if verbose {
			fmt.printf("%2d  %d      %d    %d\n", length - i, ni, pi, c)
		}
	}
	if verbose && !validate {
		fmt.printf("\ninv(%d) = %d\n", c, INV[c])
	}
	if validate {
		return 1 if c == 0 else 0
	}
	return INV[c]
}

main :: proc() {
	ss := [3]string{"236", "12345", "123456789012"}
	for s, i in ss {
		verbose := i < 2
		c := verhoeff(s, false, verbose)
		fmt.printf("\nThe check digit for '%s' is %d.\n", s, c)
		for j in 0 ..< 2 {
			sc := fmt.tprintf("%s%c", s, rune('0' + c) if j == 0 else '9')
			v := verhoeff(sc, true, verbose)
			fmt.printf("\nThe validation for '%s' is %s.\n", sc, "correct" if v != 0 else "incorrect")
		}
	}
}
