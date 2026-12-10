// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	x, y, z := "lions, tigers, and", "bears, oh my!", "(from the \"Wizard of OZ\")"
	fmt.printf("Before: x = %s; y = %s; z = %s\n", x, y, z)
	if x > y { x, y = y, x }
	if y > z { y, z = z, y }
	if x > y { x, y = y, x }
	fmt.printf("After:  x = %s; y = %s; z = %s\n", x, y, z)

	a, b, c := 77444, -12, 0
	fmt.printf("Before: x = %d; y = %d; z = %d\n", a, b, c)
	if a > b { a, b = b, a }
	if b > c { b, c = c, b }
	if a > b { a, b = b, a }
	fmt.printf("After:  x = %d; y = %d; z = %d\n", a, b, c)
}
